extends Node

@onready var speed_cloud_particles: GPUParticles3D = $"../../../SpeedCloudParticle/Particles"

@export var tier_1_ground_threshold: float = 30.0
@export var tier_2_ground_threshold: float = 50.0
@export var tier_3_ground_threshold: float = 70.0

@export var tier_1_amount: int = 10
@export var tier_1_life_time: float = 0.5
@export var tier_1_direction: Vector3 = Vector3(0, 0, 5)

@export var tier_2_amount: int = 15
@export var tier_2_life_time: float = 0.35
@export var tier_2_direction: Vector3 = Vector3(0, 0, 7.5)

@export var tier_3_amount: int = 20
@export var tier_3_life_time: float = 0.2
@export var tier_3_direction: Vector3 = Vector3(0, 0, 10)

var current_tier: int = 0
var cloud_material: ParticleProcessMaterial


func _ready() -> void:
	speed_cloud_particles.emitting = false
	speed_cloud_particles.one_shot = false
	speed_cloud_particles.local_coords = false

	var material := speed_cloud_particles.process_material as ParticleProcessMaterial
	if material == null:
		push_error("Speed cloud particles need a ParticleProcessMaterial.")
		return

	cloud_material = material.duplicate() as ParticleProcessMaterial
	speed_cloud_particles.process_material = cloud_material


func update_speed_cloud(ground_speed: float, _delta: float) -> void:
	if cloud_material == null:
		return

	var next_tier := 0
	if ground_speed >= tier_3_ground_threshold:
		next_tier = 3
	elif ground_speed >= tier_2_ground_threshold:
		next_tier = 2
	elif ground_speed >= tier_1_ground_threshold:
		next_tier = 1

	if next_tier == current_tier:
		return

	current_tier = next_tier

	match current_tier:
		0:
			speed_cloud_particles.emitting = false
		1:
			_apply_particle_settings(tier_1_amount, tier_1_life_time, tier_1_direction)
		2:
			_apply_particle_settings(tier_2_amount, tier_2_life_time, tier_2_direction)
		3:
			_apply_particle_settings(tier_3_amount, tier_3_life_time, tier_3_direction)


func _apply_particle_settings(amount: int, lifetime: float, launch_velocity: Vector3) -> void:
	var launch_speed := launch_velocity.length()

	speed_cloud_particles.amount = amount
	speed_cloud_particles.lifetime = lifetime
	cloud_material.direction = launch_velocity.normalized()
	cloud_material.initial_velocity_min = launch_speed
	cloud_material.initial_velocity_max = launch_speed
	speed_cloud_particles.emitting = true
