extends Node

# components
@onready var health_percant_label : Label = $HealthPercant
@onready var ambulance_meter_rect : TextureRect = $AmbulanceMeter
@onready var increment_meter_delay_timer : Timer = $IncrementMeterDelayTimer
# helper component
@onready var helper_change_scale : Node = $Logic/HelperChangeScale

var cached_health : int = 100
var health_percant_label_num : int = 100

func _ready() -> void:
	GLHealthMeterBus.connect('refresh_health_meter', _handle_refresh_health_meter)
	
	increment_meter_delay_timer.connect('timeout', _handle_increment_meter_delay_timeout)	
	

func _handle_refresh_health_meter() :
	
	helper_change_scale._initate()
	
	## reset any prior loading ##
	ambulance_meter_rect.material.set_shader_parameter(
		"fill_amount",
		cached_health / 100.0
	)	
	
	health_percant_label_num = cached_health
	#############################
	
	var new_health : int = GLPlayerBus.player_health
	
	# update cached health
	cached_health = new_health
	
	# update label	
	health_percant_label.text = str(cached_health) + '%'
	
	if health_percant_label_num != cached_health : 
		increment_meter_delay_timer.start()
	
	if cached_health <= 25 : 
		ambulance_meter_rect.material.set_shader_parameter("flash", true)
	else : 
		ambulance_meter_rect.material.set_shader_parameter("flash", false)
	
	
func _handle_increment_meter_delay_timeout() :
	
	var direction : int = 0	
	
	if health_percant_label_num < cached_health : 
		direction = 1
	else : 		
		direction = -1
	
	health_percant_label_num += direction
	
	
	ambulance_meter_rect.material.set_shader_parameter(
		"fill_amount",
		health_percant_label_num / 100.0
	)	
	
	# end 
	if health_percant_label_num == cached_health : 
		increment_meter_delay_timer.stop()
	
	

	
	
	
	
