extends StaticBody3D

# components
@onready var pole_rigid_body: RigidBody3D = $Pole
@onready var plate_rigid_body: RigidBody3D = $Plate
@onready var plate_mesh: MeshInstance3D = $Plate/MeshInstance3D
# helper component
@onready var initate_break : Node = $Logic/InitateBreak

var speed_reduction = 0.2

# stop sign
const STOP_SIGN_IMG = preload("res://models/env/props/physic_breaking_props/signs/plates/stop_sign/stop_sign.png")
const STOP_SIGN_NORMAL = preload("res://models/env/props/physic_breaking_props/signs/plates/stop_sign/stop_sign_normal.png")
# yield sign
const YIELD_SIGN_IMG = preload("res://models/env/props/physic_breaking_props/signs/plates/yield_sign/yield_sign.png")
const YIELD_SIGN_NORMAL = preload("res://models/env/props/physic_breaking_props/signs/plates/yield_sign/yield_sign_normal.png")
# intersection sign
const INTERSECTION_SIGN_IMG = preload("res://models/env/props/physic_breaking_props/signs/plates/intersection_sign/intersection_sign.png")
const INTERSECTION_SIGN_NORMAL = preload("res://models/env/props/physic_breaking_props/signs/plates/intersection_sign/intersection_sign_normal.png")

# sign config
@export_enum("stop_sign", "yield_sign", "intersection_sign") var sign_type: String = "stop_sign"

# impact config
const MIN_IMPACT_SPEED: float = 30.0
const PUSH_MULTIPLIER: float = 1.0
const PUSH_ANGLE: float = 60.0

var is_broken: bool = false

@export var point_amount : int = 5

func _ready() -> void:

	# disable rigid body movement
	pole_rigid_body.freeze = true
	plate_rigid_body.freeze = true

	# set sign textures
	match sign_type:
		"stop_sign":
			set_sign_material(STOP_SIGN_IMG, STOP_SIGN_NORMAL)
		"yield_sign":
			set_sign_material(YIELD_SIGN_IMG, YIELD_SIGN_NORMAL)
		"intersection_sign":
			set_sign_material(INTERSECTION_SIGN_IMG, INTERSECTION_SIGN_NORMAL)



func set_sign_material(texture: Texture2D, normal: Texture2D) -> void:

	var material := plate_mesh.get_active_material(0) as StandardMaterial3D

	if material:
		material = material.duplicate() as StandardMaterial3D

	material.albedo_texture = texture
	material.normal_texture = normal

	plate_mesh.set_surface_override_material(0, material)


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
	push_body(pole_rigid_body, ground_speed, body_position)
	push_body(plate_rigid_body, ground_speed, body_position)
	
	GLPointFireworkManagerBus.emit_signal('spawn_firework', global_position, point_amount)	
	GLPointTrackerBus.emit_signal('recieve_points', point_amount)
	
	initate_break._start()
	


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
