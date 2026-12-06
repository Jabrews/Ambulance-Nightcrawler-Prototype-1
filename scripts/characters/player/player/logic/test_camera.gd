extends Node

enum ZoomState {
	CLOSE,
	CRUISE,
	TOP_SPEED,
}

@onready var camera: Camera3D = $"../../Camera3D"
@onready var parent_player: CharacterBody3D = $"../.."
@onready var top_speed_timer: Timer = $TopSpeedTimer

@export var min_scale_in_fov: float = 55.0
@export var default_fov: float = 60.0
#@export var default_fov: float = 20.0
@export var max_scale_out_fov: float = 80.0
@export var top_speed_fov: float = 85.0

@export var camera_speed: float = 6.0
@export var camera_turn_speed: float = 5.0
@export var fov_speed: float = 3.0

# Match the max_speed on your driving script.
@export var max_driving_speed: float = 80.0

const CAM_Y_POS: float = 258.3
const STOP_ENTER_SPEED: float = 0.75
const STOP_EXIT_SPEED: float = 2.0
const TOP_SPEED_WAIT: float = 3.0

var zoom_state: ZoomState = ZoomState.CLOSE
var is_stopped: bool = true
var is_braking: bool = false

var camera_offset: Vector3
var starting_camera_basis: Basis
var starting_player_yaw: float
var camera_yaw: float


func _ready() -> void:
	var starting_transform := camera.global_transform
	camera_offset = starting_transform.origin - parent_player.global_position
	starting_camera_basis = starting_transform.basis
	starting_player_yaw = _get_player_yaw()
	camera_yaw = starting_player_yaw

	camera.top_level = true
	camera.global_transform = starting_transform
	camera.fov = default_fov

	top_speed_timer.stop()
	top_speed_timer.one_shot = true
	top_speed_timer.timeout.connect(_on_top_speed_timer_timeout)


func _process(delta: float) -> void:
	_update_follow(delta)
	_update_zoom(delta)


func _update_follow(delta: float) -> void:
	var rotation_weight := 1.0 - exp(-camera_turn_speed * delta)
	camera_yaw = lerp_angle(camera_yaw, _get_player_yaw(), rotation_weight)

	var yaw_change := camera_yaw - starting_player_yaw
	camera.global_basis = starting_camera_basis.rotated(Vector3.UP, yaw_change)

	var target_position := (
		parent_player.global_position + camera_offset.rotated(Vector3.UP, yaw_change)
	)
	var follow_weight := 1.0 - exp(-camera_speed * delta)
	var camera_position := camera.global_position.lerp(target_position, follow_weight)
	camera_position.y = CAM_Y_POS
	camera.global_position = camera_position


func _update_zoom(delta: float) -> void:
	var velocity := parent_player.velocity
	var ground_velocity := Vector2(velocity.x, velocity.z)
	var ground_speed := ground_velocity.length()

	var forward := -parent_player.global_transform.basis.z
	var ground_forward := Vector2(forward.x, forward.z).normalized()
	var forward_speed := ground_velocity.dot(ground_forward)
	var steering := absf(Input.get_axis("right", "left"))
	var max_speed := maxf(max_driving_speed, 0.001)
	var forward_speed_ratio := forward_speed / max_speed
	var alignment := forward_speed / maxf(ground_speed, 0.001)

	# Separate thresholds keep small speed changes from flipping the state.
	var stop_threshold := STOP_EXIT_SPEED if is_stopped else STOP_ENTER_SPEED
	is_stopped = ground_speed <= stop_threshold

	var brake_threshold := 0.0 if is_braking else STOP_EXIT_SPEED
	is_braking = Input.is_action_pressed("backward") and forward_speed > brake_threshold

	if is_stopped or is_braking:
		top_speed_timer.stop()
		zoom_state = ZoomState.CLOSE
	elif zoom_state == ZoomState.TOP_SPEED:
		# Give the active zoom some room for tiny steering and speed changes.
		if forward_speed_ratio < 0.92 or steering > 0.15 or alignment < 0.98:
			zoom_state = ZoomState.CRUISE
	else:
		zoom_state = ZoomState.CRUISE
		var can_start_timer := (
			forward_speed_ratio >= 0.98
			and steering <= 0.08
			and alignment >= 0.995
		)

		if can_start_timer:
			if top_speed_timer.is_stopped():
				top_speed_timer.start(TOP_SPEED_WAIT)
		else:
			top_speed_timer.stop()

	var target_fov := default_fov

	match zoom_state:
		ZoomState.CLOSE:
			target_fov = min_scale_in_fov
		ZoomState.CRUISE:
			var speed_weight := clampf(ground_speed / max_speed, 0.0, 1.0)
			target_fov = lerpf(default_fov, max_scale_out_fov, speed_weight)
		ZoomState.TOP_SPEED:
			target_fov = top_speed_fov

	camera.fov = lerpf(camera.fov, target_fov, 1.0 - exp(-fov_speed * delta))


func _on_top_speed_timer_timeout() -> void:
	if zoom_state == ZoomState.CRUISE:
		zoom_state = ZoomState.TOP_SPEED


func _get_player_yaw() -> float:
	var back := parent_player.global_transform.basis.z
	return atan2(back.x, back.z)
