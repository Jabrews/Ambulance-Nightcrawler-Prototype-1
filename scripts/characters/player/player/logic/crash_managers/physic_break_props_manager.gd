extends Node

# components
@onready var parent_player: CharacterBody3D = $"../../.."
@onready var parent_test_movement: Node = $"../../TestMovement"
@onready var crash_detect_area: Area3D = $"../../../DetectAreas/CrashDetect"


func _ready() -> void:
	crash_detect_area.body_entered.connect(_handle_crash_detect_body_entered)


func _handle_crash_detect_body_entered(body: Node3D) -> void:

	if not body.is_in_group("physic_breaking_prop"):
		return

	if not body.has_method("_apply_force_velocity"):
		push_error("Physic breaking prop crash detection found invalid object: ", body)
		return

	# apply force immediately
	_handle_collision(body)

	# slow down player slightly
	var speed_reduction = body.speed_reduction
	if speed_reduction != 0.0 : 
		parent_test_movement.reduce_ground_speed(speed_reduction)
	
	GLPlayerBus.emit_signal("apply_camera_shake", 3.0)
	
	var ground_speed: float = parent_test_movement.cached_ground_speed
	
	if ground_speed >= 80 : 
		GLPlayerBus.emit_signal('health_change_request', -15)
	
	elif ground_speed >= 60 : 
		GLPlayerBus.emit_signal('health_change_request', -10)
	



func _handle_collision(body: Node3D) -> void:

	var ground_speed: float = parent_test_movement.cached_ground_speed
	var ground_velocity: Vector3 = parent_test_movement.cached_ground_velocity

	body._apply_force_velocity(
		ground_speed,
		ground_velocity * 2,
		parent_player.global_position
	)
