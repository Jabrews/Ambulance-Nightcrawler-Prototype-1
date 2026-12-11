extends Node

# components
@onready var boost_increment_timer : Timer = $BoostIncrementTimer
@onready var boost_ready_label : Label3D = $"../../Boost/BoostReadyLabel"
# helper components
@onready var initate_boost : Node = $InitateBoost

func _ready() -> void:
	GLPlayerBus.connect('toggle_increase_boost', _handle_toggle_increase_boost)
	boost_increment_timer.connect('timeout', _handle_boost_increment_timeout)
	

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed('boost') :
		initate_boost._initate()

func _handle_toggle_increase_boost(toggle_value : bool) :
	
	# prevent if boost maxed
	if GLPlayerBus.player_boost >= 100 : 
		return
	
	
	if toggle_value : 	
		boost_increment_timer.start()
	
	else : 
		boost_increment_timer.stop()
		
	GLBoostIndicatorBus.emit_signal('refresh_boost_indicator')
	
func _handle_boost_increment_timeout() :
	
	var boost_amount := roundi(
		5.0 * GLPlayerBus.boost_increase_multiplier
	)

	GLPlayerBus.player_boost = clampi(
		GLPlayerBus.player_boost + boost_amount,
		0,
		100
	)
	
	GLBoostIndicatorBus.emit_signal('refresh_boost_indicator')
	
	# stop timer if we've reached boost
	if GLPlayerBus.player_boost >= 100 : 
		boost_increment_timer.stop()
		boost_ready_label._start()
