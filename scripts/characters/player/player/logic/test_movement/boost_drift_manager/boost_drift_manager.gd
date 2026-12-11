extends Node

# components
@onready var tire_mark_spawner: Node = $TireMarkSpawner

# drift config
@export_group("drift config")
@export var speed_threshold: float = 50.0
@export var side_pressure_threshold: float = 30.0
@export var pressure_build_rate: float = 100.0
@export var steering_threshold: float = 0.1

# boost drift config
@export_group("boost drift config")
@export var boost_drift_delay: float = 1.0

# high speed config
@export_group("high speed config")
@export var high_speed_threshold: float = 70.0
@export var high_speed_boost_multiplier: float = 2.0
@export var high_speed_retention: float = 0.75

# drift state
var left_pressure: float = 0.0
var right_pressure: float = 0.0

var is_drifting: bool = false
var boost_increasing: bool = false

# drift duration
var drift_elapsed: float = 0.0
var cached_steering_direction: float = 0.0


func update_drift(
	ground_speed: float,
	steering: float,
	delta: float
) -> void:
	
	# check drift requirements
	if (
		GLPlayerBus.freeze_movement
		or ground_speed < speed_threshold
		or absf(steering) < steering_threshold
		or GLPlayerBus.player_is_boosting 
	):
		reset_drift()
		return

	# reset drift duration when changing direction
	var steering_direction := signf(steering)

	if steering_direction != cached_steering_direction:
		drift_elapsed = 0.0
		cached_steering_direction = steering_direction

	var pressure_step := pressure_build_rate * delta

	# build pressure
	if steering < 0.0:
		left_pressure = minf(
			left_pressure + absf(steering) * pressure_step,
			side_pressure_threshold
		)

		right_pressure = 0.0

	elif steering > 0.0:
		right_pressure = minf(
			right_pressure + absf(steering) * pressure_step,
			side_pressure_threshold
		)

		left_pressure = 0.0

	# evaluate pressure
	var threshold_reached := (
		left_pressure >= side_pressure_threshold
		or right_pressure >= side_pressure_threshold
	)

	# only consider the player drifting after reaching pressure
	is_drifting = threshold_reached

	# accumulate duration only during actual drift
	if is_drifting:
		drift_elapsed += delta
	else:
		drift_elapsed = 0.0

	# evaluate boost drift duration
	var delay_reached := drift_elapsed >= boost_drift_delay

	# both requirements must be met
	var boost_drift_active := threshold_reached and delay_reached

	# faster speeds generate more boost during blue drift
	if boost_drift_active:
		var speed_progress := clampf(
			inverse_lerp(
				speed_threshold,
				high_speed_threshold,
				ground_speed
			),
			0.0,
			1.0
		)

		GLPlayerBus.boost_increase_multiplier = lerpf(
			1.0,
			high_speed_boost_multiplier,
			speed_progress
		)

	else:
		GLPlayerBus.boost_increase_multiplier = 1.0

	# generate boost during both drift types
	# only after reaching the pressure threshold
	toggle_boost_increase(threshold_reached)

	# black marks during regular drift
	# blue marks during boost drift
	tire_mark_spawner.update_tire_marks(
		threshold_reached,
		boost_drift_active,
		delta
	)


func toggle_boost_increase(toggle_value: bool) -> void:
	if boost_increasing == toggle_value:
		return

	boost_increasing = toggle_value

	GLPlayerBus.emit_signal(
		"toggle_increase_boost",
		boost_increasing
	)


func reset_drift() -> void:
	left_pressure = 0.0
	right_pressure = 0.0

	is_drifting = false

	# reset drift duration
	drift_elapsed = 0.0
	cached_steering_direction = 0.0

	GLPlayerBus.boost_increase_multiplier = 1.0

	toggle_boost_increase(false)

	tire_mark_spawner.update_tire_marks(false, false, 0.0)


func preserve_turn_speed(
	ground_velocity: Vector3,
	previous_speed: float,
	steering: float
) -> Vector3:

	if previous_speed < high_speed_threshold:
		return ground_velocity

	if absf(steering) < steering_threshold:
		return ground_velocity

	var current_speed := ground_velocity.length()

	if current_speed >= previous_speed or current_speed <= 0.001:
		return ground_velocity

	# recover some speed lost during hard turns
	var retained_speed := lerpf(
		current_speed,
		previous_speed,
		high_speed_retention * absf(steering)
	)

	return ground_velocity.normalized() * retained_speed
