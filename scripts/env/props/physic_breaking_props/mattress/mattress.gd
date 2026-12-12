extends RigidBody3D

# components
@onready var break_particle_1 : GPUParticles3D = $BreakParticle1
@onready var break_particle_2 : GPUParticles3D = $BreakParticle2
@onready var break_particle_3 : GPUParticles3D = $BreakParticle3
@onready var mattress_mesh : MeshInstance3D = $Mattress

var speed_reduction: float = 0.3

# impact config
const MIN_IMPACT_SPEED: float = 20.0
const PUSH_MULTIPLIER: float = 1.5
const PUSH_ANGLE: float = 70.0

@export var point_amount : int = 10

# break config
@export var break_delay: float = 0.5

var is_broken: bool = false


func _apply_force_velocity(
	ground_speed: float,
	_ground_velocity: Vector3,
	body_position: Vector3
) -> void:

	if is_broken:
		return

	if ground_speed < MIN_IMPACT_SPEED:
		return

	is_broken = true

	# remove from collision layer 4
	set_collision_layer_value.call_deferred(4, false)

	# push box away
	push_object(ground_speed, body_position)
	
	# wait before exploding
	await get_tree().create_timer(break_delay).timeout
	
	GLPointFireworkManagerBus.emit_signal('spawn_firework', global_position, point_amount)	
	GLPointTrackerBus.emit_signal('recieve_points', point_amount)

	break_object()


func push_object(
	ground_speed: float,
	body_position: Vector3
) -> void:

	# direction away from player
	var push_direction := global_position - body_position
	push_direction.y = 0.0

	if push_direction.is_zero_approx():
		push_direction = Vector3.FORWARD

	push_direction = push_direction.normalized()
	
	break_particle_2.emitting = true
	break_particle_3.emitting = true

	# randomize direction
	push_direction = push_direction.rotated(
		Vector3.UP,
		deg_to_rad(randf_range(-PUSH_ANGLE, PUSH_ANGLE))
	)

	# launch box
	freeze = false
	sleeping = false

	linear_velocity = push_direction * ground_speed * PUSH_MULTIPLIER


func break_object() -> void:

	# disable physics
	set_deferred("freeze", true)
	collision_layer = 0
	collision_mask = 0

	# hide box mesh
	mattress_mesh.hide()

	# play explosion particles
	break_particle_1.emitting = true

	# wait for particles
	await break_particle_1.finished

	queue_free()
