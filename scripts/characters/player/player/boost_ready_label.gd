extends Label3D

# config
@export var blink_interval: float = 0.2
@export var display_duration: float = 2.0

var blink_tween: Tween
var duration_tween: Tween


func _ready() -> void:
	hide()


func _start() -> void:
	_stop()

	show()

	# blink animation
	blink_tween = create_tween()
	blink_tween.set_loops()

	blink_tween.tween_interval(blink_interval)
	blink_tween.tween_callback(hide)

	blink_tween.tween_interval(blink_interval)
	blink_tween.tween_callback(show)

	# automatically stop after duration
	duration_tween = create_tween()
	duration_tween.tween_interval(display_duration)
	duration_tween.tween_callback(_stop)


func _stop() -> void:
	if blink_tween:
		blink_tween.kill()
		blink_tween = null

	if duration_tween:
		duration_tween.kill()
		duration_tween = null

	hide()
