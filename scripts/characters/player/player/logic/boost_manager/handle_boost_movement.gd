extends Node

# components
@onready var parent_player: CharacterBody3D = $"../../.."
@onready var parent_test_movement: Node = $"../../TestMovement"

# boost movement config
@export_group("boost movement config")
@export var boost_max_speed: float = 120.0
@export var boost_acceleration: float = 100.0
@export var boost_turn_speed: float = 2.0
@export var boost_side_grip: float = 2.0

# initial boost config
@export_group("initial boost config")
@export var initial_boost_acceleration: float = 1000
@export var initial_boost_duration: float = 2.0

# freeze config
@export var freeze_deceleration: float = 40.0

var boost_active: bool = false
var boost_elapsed: float = 0.0


func _ready() -> void:
	set_physics_process(false)

	GLPlayerBus.connect(
		"toggle_player_initated_boost",
		_handle_toggle_player_initated_boost
	)


func _handle_toggle_player_initated_boost(toggle_value: bool) -> void:
	if boost_active == toggle_value:
		return

	boost_active = toggle_value
	GLPlayerBus.player_is_boosting = toggle_value

	if boost_active:
		# reset boost duration
		boost_elapsed = 0.0

		# disable normal movement
		parent_test_movement.set_physics_process(false)

		# reset drift and boost generation
		parent_test_movement.boost_drift_manager.reset_drift()

		# clear existing knockback
		parent_test_movement.solid_tiles_manager.push_velocity = Vector3.ZERO
		parent_test_movement.solid_tiles_manager.applying_knockback = false

		# enable boost movement
		set_physics_process(true)

	else:
		# disable boost movement
		set_physics_process(false)

		# restore normal movement
		parent_test_movement.set_physics_process(true)


func _physics_process(delta: float) -> void:

	var steering := Input.get_axis("right", "left")

	var velocity := parent_player.velocity
	var ground_velocity := Vector3(velocity.x, 0.0, velocity.z)

	# determine active acceleration
	var active_acceleration: float = boost_acceleration

	if boost_elapsed < initial_boost_duration:
		active_acceleration = initial_boost_acceleration

	boost_elapsed += delta

	# frozen movement
	if GLPlayerBus.freeze_movement:
		ground_velocity = ground_velocity.move_toward(
			Vector3.ZERO,
			freeze_deceleration * delta
		)

	else:
		# steering
		parent_player.rotate_y(
			steering * boost_turn_speed * delta
		)

		# movement directions
		var forward := -parent_player.global_transform.basis.z.normalized()
		var right := parent_player.global_transform.basis.x.normalized()

		var forward_speed := ground_velocity.dot(forward)
		var sideways_speed := ground_velocity.dot(right)

		# prevent reverse movement
		forward_speed = maxf(forward_speed, 0.0)

		# force forward acceleration
		forward_speed = move_toward(
			forward_speed,
			boost_max_speed,
			active_acceleration * delta
		)

		# reduce sliding for better control
		sideways_speed *= exp(-boost_side_grip * delta)

		# reconstruct ground velocity
		ground_velocity = (
			forward * forward_speed
			+ right * sideways_speed
		)

		ground_velocity = ground_velocity.limit_length(boost_max_speed)

	# apply velocity
	parent_player.velocity = Vector3(
		ground_velocity.x,
		velocity.y,
		ground_velocity.z
	)

	# cache movement before collision
	parent_test_movement.cache_ground_movement()

	# move player
	parent_player.move_and_slide()

	# update speed particles
	parent_test_movement.speed_cloud_spawner.update_speed_cloud(
		parent_test_movement.get_ground_speed(),
		delta
	)

	# check collisions
	parent_test_movement.solid_tiles_manager.check_slide_collisions()
