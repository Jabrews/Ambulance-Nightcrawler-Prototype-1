extends Node

# components
@onready var exsplosion_animation : AnimatedSprite3D = $"../../../DeathEffects/ExsplosionAnimation"
@onready var ambulance_sprite : Sprite3D = $"../../../TestAmbulance"
@onready var lights_parent_node : Node3D = $"../../../Lights"
# broken ambulance texture
@onready var t_broken_ambulance : Texture = preload("res://models/characters/test_ambulance/death_effects/broken_ambulance.png")
# helper component
@onready var helper_toggle_scale : Node = $"../HelperToggleScale"

func _initate() :
	
	helper_toggle_scale._toggle(false)
	
	# stop player and freeze
	GLPlayerBus.freeze_movement = true
	
	# play exsplosion
	exsplosion_animation.play()
	
	await get_tree().create_timer(0.1).timeout
	
	# switch sprite to blackp
	ambulance_sprite.material_override.albedo_texture = t_broken_ambulance
	
	#GLLowHealthFrameBus.emit_signal('toggle_low_health_frame', false)
	
	# stop lights
	lights_parent_node.visible = false


	
	
