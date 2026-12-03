extends Decal

@onready var disappear_increment_timer: Timer = $DissapearIncrement

@export_range(0.01, 5.0, 0.01) var increment_wait_time: float = 0.05
@export_range(0.01, 1.0, 0.01) var fade_amount: float = 0.05

func _ready() -> void:
	disappear_increment_timer.one_shot = false
	disappear_increment_timer.timeout.connect(_handle_disappear_increment_timeout)
	disappear_increment_timer.start(increment_wait_time)


func _handle_disappear_increment_timeout() -> void:
	modulate.a = maxf(modulate.a - fade_amount, 0.0)

	if is_zero_approx(modulate.a):
		queue_free()
