extends TextureRect

var fade_in_alpha : float = 0.8
var fade_out_alpha : float = 0.2
var fade_duration : float = 0.5

var fade_tween : Tween

func _ready() -> void:
	
	modulate.a = 0.0
	
	GLLowHealthFrameBus.connect('toggle_low_health_frame', _handle_toggle_low_health_frame)

func _handle_toggle_low_health_frame(toggle_value : bool) :
	
	if fade_tween : 
		fade_tween.kill()
	
	if toggle_value : 	
		
		fade_tween = create_tween()	
		
		fade_tween.set_loops()
		
		fade_tween.tween_property(self, 'modulate:a', fade_in_alpha, fade_duration)
		fade_tween.tween_property(self, 'modulate:a', fade_out_alpha, fade_duration)
		
	else  :
		modulate.a = 0.0
		
	
		
