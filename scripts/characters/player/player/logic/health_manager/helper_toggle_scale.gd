extends Node

# componentd
@onready var ambulance_sprite: Sprite3D = $"../../../TestAmbulance"

var scale_tween: Tween
var org_scale: Vector3

@export var down_scale: Vector3 = Vector3(0.90, 0.90, 0.90)
@export var scale_wait_time: float = 0.5


func _ready() -> void:
	org_scale = ambulance_sprite.scale

func _toggle(toggle_value: bool) -> void:
	if scale_tween:
		scale_tween.kill()

	scale_tween = create_tween()
	scale_tween.set_trans(Tween.TRANS_SINE)
	scale_tween.set_ease(Tween.EASE_IN_OUT)

	if toggle_value:
		scale_tween.set_loops()

		scale_tween.tween_property(
			ambulance_sprite, "scale",
			org_scale * down_scale, scale_wait_time
		)

		scale_tween.tween_property(
			ambulance_sprite, "scale",
			org_scale, scale_wait_time
		)

	else:
		scale_tween.tween_property(
			ambulance_sprite, "scale",
			org_scale, scale_wait_time
		)
