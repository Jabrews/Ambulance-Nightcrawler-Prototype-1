extends StaticBody3D

# components
@onready var pole_bottom_rigid_body : RigidBody3D = $PoleBottom
@onready var pole_top_rigid_body: RigidBody3D = $PoleTop2
@onready var lamp_rigid_body : RigidBody3D = $Lamp
@onready var light_parent : Node3D = $Lights
# helper component
@onready var initate_break : Node = $Logic/InitateBreak

var speed_reduction = 0.6
# impact config
const MIN_IMPACT_SPEED: float = 30.0
const PUSH_MULTIPLIER: float = 1.0
const PUSH_ANGLE: float = 60.0

@export var point_amount = 10

var is_broken: bool = false

func _ready() -> void:

	# disable rigid body movement
	pole_bottom_rigid_body.freeze = true
	pole_top_rigid_body.freeze = true
	lamp_rigid_body.freeze = true

func _apply_force_velocity(ground_speed: float, _ground_velocity: Vector3, body_position: Vector3) -> void:
	
	if is_broken:
		return

	if ground_speed < MIN_IMPACT_SPEED:
		return
	
	set_collision_layer_value(4, false)

	is_broken = true

	# defer physics changes
	_break_sign.call_deferred(ground_speed, body_position)


func _break_sign(
	ground_speed: float,
	body_position: Vector3
) -> void:

	# disable original static body collisions
	collision_layer = 0
	collision_mask = 0


	# launch both pieces independently
	push_body(pole_bottom_rigid_body, ground_speed, body_position)
	push_body(pole_top_rigid_body, ground_speed, body_position)
	push_body(lamp_rigid_body, ground_speed, body_position)
	
	light_parent.visible = false
	
	initate_break._start()
	
	GLPointFireworkManagerBus.emit_signal('spawn_firework', global_position, point_amount)	
	GLPointTrackerBus.emit_signal('recieve_points', point_amount)
	


func push_body(body: RigidBody3D, ground_speed: float, body_position: Vector3) -> void:

	# activate physics
	body.freeze = false
	body.sleeping = false

	# direction away from impact
	var push_direction := body.global_position - body_position
	push_direction.y = 0.0

	if push_direction.is_zero_approx():
		push_direction = Vector3.FORWARD

	push_direction = push_direction.normalized()

	# randomize direction independently
	push_direction = push_direction.rotated(
		Vector3.UP,
		deg_to_rad(randf_range(-PUSH_ANGLE, PUSH_ANGLE))
	)

	# launch body
	body.linear_velocity = (
		push_direction * ground_speed * PUSH_MULTIPLIER
	)
