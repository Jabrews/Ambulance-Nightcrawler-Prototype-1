extends Area3D

var ground_speed : float
var ground_velocity : Vector3
var body_postion : Vector3


func _ready() -> void:
	monitoring = false
	
	connect('body_entered', _handle_body_entered)

func _activate(new_ground_speed : float, new_ground_velocity : Vector3, new_body_postion : Vector3): 
	
	ground_speed = new_ground_speed
	ground_velocity = new_ground_velocity
	body_postion = new_body_postion
	
	set_deferred('monitoring', true)
	
	await get_tree().create_timer(2.0).timeout
	
	monitoring = false

func _handle_body_entered(body : Node3D) :
	
	if body.is_in_group('rigid_props') : 
	
		if not body.has_method("_apply_force_velocity"):
			push_error("Rigid prop crash detection found invalid object: ", body)
			return
		
		body._apply_force_velocity(ground_speed, ground_velocity / 2, body_postion)
	
		
	
