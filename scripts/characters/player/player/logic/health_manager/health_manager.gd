extends Node

# helper components
@onready var helper_toggle_scale: Node = $HelperToggleScale
@onready var initate_death : Node = $InitateDeath
# smoke particle components
@onready var flying_smoke_particle: GPUParticles3D = $"../../SmokeParticles/FlyingSmokeParticle"
@onready var center_smoke_particle: GPUParticles3D = $"../../SmokeParticles/CenterSmokeParticle"
@onready var center_red_particle: GPUParticles3D = $"../../SmokeParticles/CenterRedParticle"
@onready var center_orange_particle: GPUParticles3D = $"../../SmokeParticles/CenterOrangeParticle"

# health thresholds
@export var smoke_threshold: int = 50
@export var fire_threshold: int = 25

# flying smoke particle amount
var tier_one_amount : int = 25
var tier_two_amount : int = 35

var scale_enabled: bool = false


func _ready() -> void:
	helper_toggle_scale._toggle(false)

	GLPlayerBus.connect(
		"health_change_request",
		_handle_health_change_request
	)
	GLPlayerBus.connect(
		'player_crash_fire_barrell',
		_handle_player_crash_fire_barrell,
	)

	refresh_visuals()


func _handle_health_change_request(amount: int) -> void:
	
	# prevent health change during boost	
	if GLPlayerBus.player_is_boosting : 
		return
	
	
	var new_health: int = GLPlayerBus.player_health + amount
	GLPlayerBus.player_health = clampi(new_health, 0, 100)

	GLHealthMeterBus.emit_signal("refresh_health_meter")

	refresh_visuals()
	
	if GLPlayerBus.player_health <= 0 : 
		initate_death._initate()
		


func refresh_visuals() -> void:
	var health: int = GLPlayerBus.player_health

	var smoke_enabled: bool = health <= smoke_threshold
	var fire_enabled: bool = health <= fire_threshold
	
	if health <= fire_threshold:
		
		GLLowHealthFrameBus.emit_signal('toggle_low_health_frame', true)
		
		flying_smoke_particle.amount = tier_two_amount

	elif health <= smoke_threshold:
		flying_smoke_particle.amount = tier_one_amount

	# smoke particles
	flying_smoke_particle.emitting = smoke_enabled
	center_smoke_particle.emitting = smoke_enabled

	# fire particles
	center_red_particle.emitting = fire_enabled
	center_orange_particle.emitting = fire_enabled

	# only toggle scale when state changes
	if scale_enabled != fire_enabled:
		scale_enabled = fire_enabled
		helper_toggle_scale._toggle(scale_enabled)
	
func _handle_player_crash_fire_barrell() :
	
	## hack for timing of default physcial props damange
	
	var player_health : int = GLPlayerBus.player_health
	
	await get_tree().process_frame
	
	if player_health <= 0 : 
		return
	###################################################
	
	
	if player_health <= fire_threshold :
		initate_death._initate()
	
	else : 
		if player_health >= fire_threshold : 
			GLPlayerBus.player_health = fire_threshold - 1
			
			GLHealthMeterBus.emit_signal("refresh_health_meter")
			
			refresh_visuals()
			
			GLLowHealthFrameBus.emit_signal('toggle_low_health_frame', true)
	
	
	
	
