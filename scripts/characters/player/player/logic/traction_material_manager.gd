extends Node

# components
@onready var parent_player : CharacterBody3D = $"../.."
@onready var test_label : Label3D = $"../../TESTLABEL"


var current_material : String = 'road'

func _ready() -> void:
	GLPlayerBus.connect('player_entered_material', _handle_player_entered_material)

func _handle_player_entered_material(new_material_type : String) :
	
	if new_material_type == current_material : 
		return
	
	match new_material_type :
		'road' :
			parent_player.scale = Vector3(1.0, 1.0, 1.0)
		'side_walk' : 	
			parent_player.scale = Vector3(1.02, 1.02, 1.02)
		'building_line': 
			parent_player.scale = Vector3(1.04, 1.04, 1.04)
		
	current_material = new_material_type
	
	test_label.text = str(new_material_type)
	
	

	
	
