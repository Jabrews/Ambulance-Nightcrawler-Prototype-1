extends Node

# components
@onready var parent_player: CharacterBody3D = $"../.."
@onready var boost_drift_manager: Node = $BoostDriftManager
@onready var speed_cloud_spawner: Node = $SpeedCloudSpawner

# crash managers
@onready var solid_tiles_manager: Node = $"../CrashManagers/SolidTilesManager"

# movement config
@export var max_speed: float = 80.0
@export var max_reverse_speed: float = 30.0
@export var acceleration: float = 20.0
@export var brake_strength: float = 50.0
@export var friction: float = 10.0
@export var max_turn_speed: float = 4.0
@export var min_turn_speed: float = 2.0
@export var side_grip: float = 1.5
@export var burnout_max_speed: float = 2.0

# freeze config
@export var freeze_deceleration: float = 40.0

# cached movement before collision
var cached_ground_speed: float = 0.0
var cached_ground_velocity: Vector3 = Vector3.ZERO


func _physics_process(delta: float) -> void:

	var throttle := Input.get_axis("backward", "forward")
	var steering := Input.get_axis("right", "left")

	var both_pedals := (
		Input.is_action_pressed("forward")
		and Input.is_action_pressed("backward")
	)

	var velocity := parent_player.velocity
	var ground_velocity := Vector3(velocity.x, 0.0, velocity.z)

	# frozen movement or boosting
	if GLPlayerBus.freeze_movement or GLPlayerBus.player_is_boosting:

		ground_velocity = ground_velocity.move_toward(
			Vector3.ZERO,
			freeze_deceleration * delta
		)

	# normal movement
	else:

		if both_pedals:
			if ground_velocity.length() <= burnout_max_speed:
				ground_velocity = Vector3.ZERO
			else:
				ground_velocity = ground_velocity.move_toward(
					Vector3.ZERO, brake_strength * delta
				)

		# cache speed before turning
		var previous_ground_speed := ground_velocity.length()

		var forward := -parent_player.global_transform.basis.z.normalized()

		var speed_ratio := clampf(
			ground_velocity.dot(forward) / max_speed,
			-1.0, 1.0
		)

		# decrease turn speed as ground speed increases
		var turn_speed_ratio := clampf(
			previous_ground_speed / max_speed,
			0.0, 1.0
		)

		var current_turn_speed := lerpf(
			max_turn_speed,
			min_turn_speed,
			turn_speed_ratio
		)

		parent_player.rotate_y(
			steering * current_turn_speed * speed_ratio * delta
		)

		if not both_pedals:
			forward = -parent_player.global_transform.basis.z.normalized()
			var right := parent_player.global_transform.basis.x.normalized()

			var forward_speed := ground_velocity.dot(forward)
			var sideways_speed := ground_velocity.dot(right)

			var target_speed := 0.0
			var speed_change := friction

			if throttle != 0.0:
				if forward_speed * throttle < 0.0:
					speed_change = brake_strength
				else:
					target_speed = throttle * (
						max_speed if throttle > 0.0 else max_reverse_speed
					)
					speed_change = acceleration

			forward_speed = move_toward(
				forward_speed,
				target_speed,
				speed_change * delta
			)

			sideways_speed *= exp(-side_grip * delta)

			ground_velocity = (
				forward * forward_speed
				+ right * sideways_speed
			)

			# retain speed during high-speed forward turns
			if throttle > 0.0 and forward_speed > 0.0:
				ground_velocity = boost_drift_manager.preserve_turn_speed(
					ground_velocity,
					previous_ground_speed,
					steering
				)

	parent_player.velocity = Vector3(
		ground_velocity.x,
		velocity.y,
		ground_velocity.z
	)

	# apply existing knockback
	solid_tiles_manager.apply_push_velocity(delta)

	# cache movement before collision
	cache_ground_movement()

	# move player
	parent_player.move_and_slide()

	var ground_speed: float = get_ground_speed()

	# boost drift manager
	boost_drift_manager.update_drift(
		ground_speed,
		steering,
		delta
	)

	# speed cloud spawner
	speed_cloud_spawner.update_speed_cloud(ground_speed, delta)

	# crash managers
	solid_tiles_manager.check_slide_collisions()


func get_ground_speed() -> float:
	var moved_velocity := parent_player.velocity
	return Vector2(moved_velocity.x, moved_velocity.z).length()


func cache_ground_movement() -> void:
	cached_ground_velocity = Vector3(
		parent_player.velocity.x,
		0.0,
		parent_player.velocity.z
	)

	cached_ground_speed = cached_ground_velocity.length()


func reduce_ground_speed(amount: float) -> void:

	# prevent if boosting
	if GLPlayerBus.player_is_boosting:
		return

	amount = clampf(amount, 0.0, 1.0)

	parent_player.velocity.x *= 1.0 - amount
	parent_player.velocity.z *= 1.0 - amount
