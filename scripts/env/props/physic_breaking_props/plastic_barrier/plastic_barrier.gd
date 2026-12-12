extends RigidBody3D

# components
@onready var break_particle_1 : GPUParticles3D = $BreakParticle1
@onready var plastic_barrier_mesh : MeshInstance3D = $PlasticBarrier

var speed_reduction: float = 0.2

# impact config
const MIN_IMPACT_SPEED: float = 40.0
const PUSH_MULTIPLIER: float = 1.5
const PUSH_ANGLE: float = 70.0

# for pushing up into the air
const UPWARD_FORCE: float = 0.5
const ROTATION_FORCE: float = 8.0

# break config
@export var break_delay: float = 1.2

@export var point_amount : int = 5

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

	# randomize direction
	push_direction = push_direction.rotated(
		Vector3.UP,
		deg_to_rad(randf_range(-PUSH_ANGLE, PUSH_ANGLE))
	)

	# launch barrier
	freeze = false
	sleeping = false

	linear_velocity = push_direction * ground_speed * PUSH_MULTIPLIER

	# upward velocity
	linear_velocity.y = ground_speed * UPWARD_FORCE

	# random tumbling
	angular_velocity = Vector3(
		randf_range(-ROTATION_FORCE, ROTATION_FORCE),
		randf_range(-ROTATION_FORCE, ROTATION_FORCE),
		randf_range(-ROTATION_FORCE, ROTATION_FORCE)
	)


func break_object() -> void:

	# disable physics
	set_deferred("freeze", true)
	collision_layer = 0
	collision_mask = 0

	# play explosion particles
	break_particle_1.emitting = true
	
	plastic_barrier_mesh.visible = false

	# wait for particles
	await break_particle_1.finished

	queue_free()
