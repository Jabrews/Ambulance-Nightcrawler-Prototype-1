extends Node

# components
@onready var left_mesh : MeshInstance3D = $LeftMesh
@onready var right_mesh : MeshInstance3D = $RightMesh
@onready var left_light : OmniLight3D = $LeftLight
@onready var right_light : OmniLight3D = $RightLight
# head lights
@onready var left_headlight : SpotLight3D = $"../Headlights/LeftHeadLight"
@onready var right_headlight : SpotLight3D = $"../Headlights/RightHeadLight"



var red_on_color : Color = Color("ff0000")
var red_off_color : Color = Color("cc6666ff")

var left_material: StandardMaterial3D
var right_material: StandardMaterial3D

var lights_on : bool = false 

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed('backward') :
		_toggle_active(true)
	if Input.is_action_just_released('backward') : 
		_toggle_active(false)

func _ready() -> void:
	left_material = left_mesh.get_active_material(0).duplicate() as StandardMaterial3D
	right_material = right_mesh.get_active_material(0).duplicate() as StandardMaterial3D

	left_mesh.set_surface_override_material(0, left_material)
	right_mesh.set_surface_override_material(0, right_material)

	refresh_lights()


func _toggle_active(toggle_value : bool) : 
	
	if toggle_value == lights_on : 
		return
	
	lights_on = toggle_value
	
	refresh_lights()
	
func refresh_lights() -> void:
	
	left_light.visible = lights_on
	right_light.visible = lights_on
	
	# headlights (turn off when reversing
	left_headlight.visible =  !lights_on
	right_headlight.visible =  !lights_on

	left_material.albedo_color = red_on_color if lights_on else red_off_color 
	right_material.albedo_color = red_on_color if lights_on else red_off_color 
	
	
	
