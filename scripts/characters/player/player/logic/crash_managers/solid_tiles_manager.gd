extends Node

# components
@onready var parent_player: CharacterBody3D = $"../../.."
@onready var parent_test_movement: Node = $"../../TestMovement"
@onready var crash_detect_area: Area3D = $"../../../DetectAreas/CrashDetect"

# particle stuff
@onready var crash_particle_parent_node: Node = $CrashParticleParentNode
@onready var crash_particle_ps: PackedScene = preload("res://scenes/characters/player/crash_particle.tscn")
@onready var crash_particle_pos: Node3D = $"../../../CrashParticlePos"

# ground thresholds
@export_group("ground tier thresholds")
@export var tier_1_ground_threshold: float = 35.0
@export var tier_2_ground_threshold: float = 50.0
@export var tier_3_ground_threshold: float = 70.0
@export var tier_4_ground_threshold: float = 80.0

# push config
@export_group("push player config")
@export var push_decay: float = 30.0
@export var tier_1_solid_tile_push_force: float = 15.0
@export var tier_2_solid_tile_push_force: float = 20.0
@export var tier_3_solid_tile_push_force: float = 30.0
@export var tier_4_solid_tile_push_force: float = 40.0

# camera shake config
@export_group("cam shake amount")
@export var tier_1_cam_shake_amount: float = 3
@export var tier_2_cam_shake_amount: float = 5
@export var tier_3_cam_shake_amount: float = 10
@export var tier_4_cam_shake_amount: float = 12

# spinout config
@export_group("spinout config")
@export var tier_3_spin_degrees: float = 25.0
@export var tier_4_spin_degrees: float = 50.0
@export var spin_duration: float = 0.4

var spin_tween: Tween

var push_velocity: Vector3 = Vector3.ZERO
var applying_knockback: bool = false


func _ready() -> void:
	crash_detect_area.body_entered.connect(_handle_crash_detect_body_entered)


func _handle_crash_detect_body_entered(body: Node3D) -> void:
	_handle_collision(body)


func check_slide_collisions() -> void:
	if applying_knockback:
		return

	for i in range(parent_player.get_slide_collision_count()):
		var collision := parent_player.get_slide_collision(i)
		var body := collision.get_collider() as Node3D

		if is_instance_valid(body):
			_handle_collision(body, collision.get_normal())


func _handle_collision(body: Node3D, collision_normal: Vector3 = Vector3.ZERO) -> void:

	# prevent crashes during knockback
	if applying_knockback or not push_velocity.is_zero_approx():
		return

	if not body.is_in_group("solid_tiles") and not body.is_in_group("static_prop"):
		return

	var ground_speed: float = parent_test_movement.cached_ground_speed

	# ignore low speed collisions
	if ground_speed < tier_1_ground_threshold:
		return

	# effects shared by all collision tiers
	spawn_collision_particle()
	crash_destroy_rigid_props()

	# prevent negative crash effects while boosting
	# HACK. should seperate this because all crash manager use player somewhere
	if GLPlayerBus.player_is_boosting:
		return

	# Tier 4
	if ground_speed >= tier_4_ground_threshold:
		_apply_crash_effects(
			tier_4_solid_tile_push_force,
			tier_4_cam_shake_amount,
			20,
			body,
			collision_normal,
			tier_4_spin_degrees
		)

	# Tier 3
	elif ground_speed >= tier_3_ground_threshold:
		_apply_crash_effects(
			tier_3_solid_tile_push_force,
			tier_3_cam_shake_amount,
			15,
			body,
			collision_normal,
			tier_3_spin_degrees
		)

	# Tier 2
	elif ground_speed >= tier_2_ground_threshold:
		_apply_crash_effects(
			tier_2_solid_tile_push_force,
			tier_2_cam_shake_amount,
			10,
			body,
			collision_normal
		)

	# Tier 1
	else:
		_apply_crash_effects(
			tier_1_solid_tile_push_force,
			tier_1_cam_shake_amount,
			0,
			body,
			collision_normal
		)


func _apply_crash_effects(
	push_force: float,
	shake_amount: float,
	damage: int,
	body: Node3D,
	collision_normal: Vector3,
	spin_degrees: float = 0.0
) -> void:

	# apply knockback
	push_player(push_force)

	# apply spinout
	if spin_degrees > 0.0:
		spin_player(spin_degrees, body, collision_normal)

	# apply damage
	if damage > 0:
		GLPlayerBus.emit_signal("health_change_request", -damage)

	# apply camera shake
	GLPlayerBus.emit_signal("apply_camera_shake", shake_amount)


func spawn_collision_particle() -> void:
	var crash_particle_instance: GPUParticles3D = crash_particle_ps.instantiate()

	crash_particle_parent_node.add_child(crash_particle_instance)
	crash_particle_instance.global_position = crash_particle_pos.global_position


func push_player(push_force: float) -> void:
	var ground_velocity: Vector3 = parent_test_movement.cached_ground_velocity

	if ground_velocity.is_zero_approx():
		return

	var push_direction := -ground_velocity.normalized()

	push_velocity = push_direction * push_force


func spin_player(
	spin_degrees: float,
	body: Node3D,
	collision_normal: Vector3
) -> void:

	var away_direction := collision_normal

	# fallback for Area3D collisions
	if away_direction.is_zero_approx():
		away_direction = (
			parent_player.global_position - body.global_position
		)

	# only use horizontal direction
	away_direction.y = 0.0
	away_direction = away_direction.normalized()

	# get player forward direction
	var forward := -parent_player.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	# determine which direction to spin
	var spin_direction := forward.cross(away_direction).y

	# head-on collisions choose a random direction
	if absf(spin_direction) < 0.05:
		spin_direction = -1.0 if randf() < 0.5 else 1.0
	else:
		spin_direction = signf(spin_direction)

	# prevent overlapping spin tweens
	if spin_tween and spin_tween.is_valid():
		spin_tween.kill()

	var target_rotation := (
		parent_player.rotation.y
		+ deg_to_rad(spin_degrees) * spin_direction
	)

	spin_tween = create_tween()
	spin_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	spin_tween.set_trans(Tween.TRANS_QUAD)
	spin_tween.set_ease(Tween.EASE_OUT)

	spin_tween.tween_property(
		parent_player,
		"rotation:y",
		target_rotation,
		spin_duration
	)


# called on parent BEFORE move_and_slide()
func apply_push_velocity(delta: float) -> void:
	applying_knockback = not push_velocity.is_zero_approx()

	if not applying_knockback:
		return

	# temporarily override horizontal movement
	parent_player.velocity.x = push_velocity.x
	parent_player.velocity.z = push_velocity.z

	# gradually reduce knockback
	push_velocity = push_velocity.move_toward(
		Vector3.ZERO,
		push_decay * delta
	)


func crash_destroy_rigid_props() -> void:
	for node: Node3D in crash_detect_area.get_overlapping_bodies():
		if node.is_in_group("rigid_props"):
			node.break_object()
