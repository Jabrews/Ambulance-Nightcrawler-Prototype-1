extends Node3D

# components
@onready var red_mesh : MeshInstance3D =  $RedMesh
@onready var blue_mesh : MeshInstance3D = $BlueMesh
@onready var red_light : OmniLight3D = $RedLight
@onready var blue_light : OmniLight3D = $BlueLight
@onready var interval_switch_timer : Timer = $IntervalSwitchTimer

var red_material: StandardMaterial3D
var blue_material: StandardMaterial3D


var current_color : String = 'blue'

var blue_on_color : Color = Color("0000ff")
var red_on_color : Color = Color("ff0000")

var blue_off_color : Color = Color("6666ccff")
var red_off_color : Color = Color("cc6666ff")

func _ready() -> void:
	red_material = red_mesh.get_active_material(0).duplicate() as StandardMaterial3D
	blue_material = blue_mesh.get_active_material(0).duplicate() as StandardMaterial3D

	red_mesh.set_surface_override_material(0, red_material)
	blue_mesh.set_surface_override_material(0, blue_material)

	refresh_lights()
	interval_switch_timer.timeout.connect(_handle_interval_switch_timeout)

func _handle_interval_switch_timeout() :
	
	if current_color == 'blue' : 	
		current_color = 'red'
	
	else : 
		current_color = 'blue'
	
	refresh_lights()
	


func refresh_lights() -> void:
	var blue_active := current_color == "blue"

	blue_light.visible = blue_active
	red_light.visible = not blue_active

	blue_material.albedo_color = blue_on_color if blue_active else blue_off_color
	red_material.albedo_color = red_off_color if blue_active else red_on_color

	

	
