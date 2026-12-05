extends Node

# components
@onready var parent_player: CharacterBody3D = $"../../.."
@onready var parent_test_movement: Node = $"../../TestMovement"
@onready var crash_detect_area: Area3D = $"../../../DetectAreas/CrashDetect"

# collision config
@export var repeat_force_interval: float = 0.5

# overlapping rigid props and their cooldowns
var overlapping_props: Dictionary = {}


func _ready() -> void:
	crash_detect_area.body_entered.connect(_handle_crash_detect_body_entered)
	crash_detect_area.body_exited.connect(_handle_crash_detect_body_exited)


func _physics_process(delta: float) -> void:

	for body in overlapping_props.keys():

		# remove deleted props
		if not is_instance_valid(body):
			overlapping_props.erase(body)
			continue

		# decrease cooldown
		overlapping_props[body] -= delta

		# apply force again
		if overlapping_props[body] <= 0.0:
			overlapping_props[body] = repeat_force_interval
			_handle_collision(body)


func _handle_crash_detect_body_entered(body: Node3D) -> void:

	if not body.is_in_group("rigid_props"):
		return

	if not body.has_method("_apply_force_velocity"):
		push_error("Rigid prop crash detection found invalid object: ", body)
		return

	# register overlapping prop
	overlapping_props[body] = repeat_force_interval

	# apply initial force immediately
	_handle_collision(body)


func _handle_crash_detect_body_exited(body: Node3D) -> void:

	overlapping_props.erase(body)


func _handle_collision(body: Node3D) -> void:

	var ground_speed: float = parent_test_movement.cached_ground_speed
	var ground_velocity: Vector3 = parent_test_movement.cached_ground_velocity

	body._apply_force_velocity(
		ground_speed,
		ground_velocity * 2,
		parent_player.global_position
	)

	# slow down player slightly
