extends RigidBody3D

# components
@onready var crash_particles: GPUParticles3D = $CrashParticles
@onready var break_particle: GPUParticles3D = $BreakParticle
@onready var prop_mesh: MeshInstance3D = $MeshInstance3D
# detect collision
@onready var detect_collision_area : Area3D = $DetectCollision
@onready var detect_collision_shape : CollisionShape3D = $DetectCollision/CollisionShape3D

# rigid prop core
@export var prop_hp: int = 1

# impact config
const MIN_IMPACT_SPEED: float = 25.0
const PUSH_ANGLE: float = 75.0
const PUSH_SPEED_MULTIPLIER: float = 1.5

# friction
@export var movement_damping: float = 2.0
@export var rotation_damping: float = 1.0

# break config
const BREAK_DELAY: float = 0.6
const BREAK_DURATION: float = 0.3

# points
@export var point_amount : int = 10

var is_breaking: bool = false



func _ready() -> void:
	# prevent going up y
	axis_lock_linear_y = true

	# movement resistance
	linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	linear_damp = movement_damping

	angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	angular_damp = rotation_damping

	# particle stuff
	crash_particles.one_shot = true
	break_particle.one_shot = true
	crash_particles.emitting = false
	break_particle.emitting = false

	# friction & bounce
	var physics_material := PhysicsMaterial.new()
	physics_material.bounce = 0.6
	physics_material.friction = 0.5
	physics_material_override = physics_material

	var sphere := detect_collision_shape.shape as SphereShape3D
	sphere.radius = 8.0


func _apply_force_velocity(ground_speed: float, ground_velocity: Vector3, body_position: Vector3) -> void:

	if is_breaking:
		return

	# push object away
	push_object(ground_speed, body_position)

	detect_collision_area._activate(ground_speed, ground_velocity, body_position)

	# ignore weak impacts
	if ground_speed < MIN_IMPACT_SPEED:
		return

	# crash particles
	crash_particles.restart()
	crash_particles.emitting = true

	# remove one health per hit
	prop_hp -= 1

	if prop_hp <= 0:
		break_object()


func push_object( ground_speed: float, body_position: Vector3) -> void:

	# direction away from player
	var push_direction := global_position - body_position
	push_direction.y = 0.0

	if push_direction.is_zero_approx():
		push_direction = Vector3.FORWARD

	push_direction = push_direction.normalized()

	# randomize direction
	var random_angle := deg_to_rad(
		randf_range(-PUSH_ANGLE, PUSH_ANGLE)
	)

	push_direction = push_direction.rotated(
		Vector3.UP,
		random_angle
	)

	# launch object
	linear_velocity = push_direction * ground_speed * PUSH_SPEED_MULTIPLIER



func break_object() -> void:

	is_breaking = true

	# allow object to travel before breaking
	await get_tree().create_timer(BREAK_DELAY).timeout

	# disable physics
	set_deferred("freeze", true)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)

	# break particles
	break_particle.restart()
	break_particle.emitting = true

	# shrink mesh
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_IN)

	tween.tween_property(
		prop_mesh,
		"scale",
		Vector3.ZERO,
		BREAK_DURATION
	)
	
	GLPointFireworkManagerBus.emit_signal('spawn_firework', global_position, point_amount)	
	GLPointTrackerBus.emit_signal('recieve_points', point_amount)

	# wait for particles and animation
	await get_tree().create_timer(1.0).timeout
	


	queue_free()
