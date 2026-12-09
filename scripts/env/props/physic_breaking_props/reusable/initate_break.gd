extends Node

# components
@export var parent_body: Node3D
@export var meshes: Array[MeshInstance3D] = []

@onready var break_duration_timer: Timer = $BreakDuration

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

	# validate meshes
	var valid_meshes: Array[MeshInstance3D] = []

	for mesh in meshes:
		if is_instance_valid(mesh):
			valid_meshes.append(mesh)

	# shrink all meshes simultaneously
	if not valid_meshes.is_empty():
		var tween := create_tween()
		tween.set_parallel(true)
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_IN)

		for mesh in valid_meshes:
			tween.tween_property(
				mesh, "scale", Vector3.ZERO, shrink_duration
			)

		await tween.finished

	# remove parent object
	if is_instance_valid(parent_body):
		parent_body.queue_free()
