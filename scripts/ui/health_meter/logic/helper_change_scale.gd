extends Node

# components
@onready var parent_health_meter: Control = $"../.."

var org_scale: Vector2
var scale_tween: Tween

@export var scale_wait: float = 0.1
@export var scale_up: Vector2 = Vector2(1.2, 1.2)
@export var scale_repeat_intervals: int = 4



func _ready() -> void:
	org_scale = parent_health_meter.scale


func _initate() -> void:
	if scale_tween:
		scale_tween.kill()

	parent_health_meter.scale = org_scale

	if scale_repeat_intervals <= 0:
		return

	scale_tween = create_tween()
	scale_tween.set_loops(scale_repeat_intervals)
	scale_tween.set_trans(Tween.TRANS_SINE)
	scale_tween.set_ease(Tween.EASE_IN_OUT)

	scale_tween.tween_property(
		parent_health_meter, "scale",
		org_scale * scale_up, scale_wait
	)

	scale_tween.tween_property(
		parent_health_meter, "scale",
		org_scale, scale_wait
	)
