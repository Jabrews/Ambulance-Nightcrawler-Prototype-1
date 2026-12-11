extends Node

# components
@onready var parent_player : CharacterBody3D = $"../../.."
@onready var boost_duration_timer : Timer = $BoostDurationTimer
@onready var boost_ready_label : Label3D = $"../../../Boost/BoostReadyLabel"
@onready var blue_particle : GPUParticles3D = $"../../../Boost/BlueParticle"
@onready var cyan_particle : GPUParticles3D = $"../../../Boost/CyanParticle"
# helper component
@onready var handle_boost_movement : Node = $"../HandleBoostMovement"

@export var boost_duration : float = 3.0

func _ready() -> void:
	boost_duration_timer.wait_time = boost_duration
	
	boost_duration_timer.connect('timeout', _handle_boost_duration_timeout)	
	

func _initate() :
	
	# only when boost is active
	if GLPlayerBus.player_boost != 100 : 	
		return
	
	# dont allow re boosting
	if GLPlayerBus.player_is_boosting : 
		return
	
	# stop label 
	boost_ready_label._stop()
	
	# let other components know
	GLPlayerBus.player_is_boosting = true	
	GLPlayerBus.emit_signal('toggle_player_initated_boost', true)
	
	# reset boost
	GLPlayerBus.player_boost = 0
	GLBoostIndicatorBus.emit_signal('refresh_boost_indicator')
	
	# boost effects	
	blue_particle.emitting = true
	cyan_particle.emitting = true
	
	boost_duration_timer.start()	
	
	parent_player.set_collision_mask_value(4, false)
	
	GLBoostFrameBus.emit_signal('toggle_boost_frame', true)
	
	# need to show it depeleting before it finishes	
	await get_tree().create_timer(boost_duration - 1).timeout
	
	GLBoostFrameBus.emit_signal('toggle_boost_frame', false)
	
	
	
	
func _handle_boost_duration_timeout() :
	GLPlayerBus.emit_signal('toggle_player_initated_boost', false)
	blue_particle.emitting = false 
	cyan_particle.emitting = false 
	GLPlayerBus.player_is_boosting = false 
	parent_player.set_collision_mask_value(4, true)
	
	
	
	
