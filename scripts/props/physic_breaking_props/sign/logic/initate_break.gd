extends Node

# components
@onready var parent_sign: StaticBody3D = $"../.."
@onready var break_duration_timer: Timer = $BreakDuration
@onready var pole_mesh: MeshInstance3D = $"../../Pole/Cube"
@onready var plate_mesh: MeshInstance3D = $"../../Plate/MeshInstance3D"

# break config
@export var break_wait_time: float = 5.0
@export var shrink_duration: float = 0.25

var is_breaking: bool = false


func _ready() -> void:
	break_duration_timer.one_shot = true
	break_duration_timer.timeout.connect(_handle_break_duration_timeout)


func _start() -> void:

	if is_breaking:
		return

	is_breaking = true

	# wait before shrinking
	break_duration_timer.start(break_wait_time)


func _handle_break_duration_timeout() -> void:

	# shrink both meshes simultaneously
	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)

	tween.tween_property(
		pole_mesh, "scale", Vector3.ZERO, shrink_duration
	)

	tween.tween_property(
		plate_mesh, "scale", Vector3.ZERO, shrink_duration
	)

	await tween.finished

	parent_sign.queue_free()
