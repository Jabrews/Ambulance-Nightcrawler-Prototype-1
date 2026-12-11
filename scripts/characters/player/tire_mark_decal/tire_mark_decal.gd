extends Decal

@onready var disappear_increment_timer: Timer = $DissapearIncrement

@export_range(0.01, 5.0, 0.01) var increment_wait_time: float = 0.05
@export_range(0.01, 1.0, 0.01) var fade_amount: float = 0.05

var org_emission_energy: float
var org_alpha: float


func _ready() -> void:
	
	distance_fade_enabled = false
	upper_fade = 0.0
	lower_fade = 0.0
	normal_fade = 0.0
	
	disappear_increment_timer.one_shot = false
	disappear_increment_timer.timeout.connect(_handle_disappear_increment_timeout)

	# cache after spawner configures decal
	call_deferred("_initiate_fade")
	



func _initiate_fade() -> void:
	org_emission_energy = emission_energy
	org_alpha = modulate.a

	disappear_increment_timer.start(increment_wait_time)


func _handle_disappear_increment_timeout() -> void:
	# fade albedo
	modulate.a = maxf(modulate.a - fade_amount, 0.0)

	# fade emission proportionally
	var fade_ratio := modulate.a / maxf(org_alpha, 0.001)
	emission_energy = org_emission_energy * fade_ratio

	if is_zero_approx(modulate.a):
		queue_free()
