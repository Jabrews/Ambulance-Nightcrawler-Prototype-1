extends TextureRect

# config
@export var fade_in_duration: float = 0.5
@export var fade_out_duration: float = 1.0

var fade_tween: Tween


func _ready() -> void:
	modulate.a = 0.0
	hide()
	
	GLBoostFrameBus.connect('toggle_boost_frame', _toggle_boost_frame)


func _toggle_boost_frame(toggle_value: bool) -> void:
	if fade_tween:
		fade_tween.kill()

	fade_tween = create_tween()
	fade_tween.set_trans(Tween.TRANS_SINE)
	fade_tween.set_ease(Tween.EASE_OUT)

	if toggle_value:
		show()

		fade_tween.tween_property(
			self, "modulate:a", 1.0, fade_in_duration
		)

	else:
		fade_tween.tween_property(
			self, "modulate:a", 0.0, fade_out_duration
		)

		fade_tween.tween_callback(hide)
