extends Area3D

@export var transparency_meshes : Array[MeshInstance3D] = []
@export var transparency_level : float = 0.5

func _ready() -> void:
	self.connect('body_entered', _handle_body_entered)
	self.connect('body_exited', _handle_body_exited)
	

	
	
func _handle_body_entered(body : Node3D) :
	
	if not body.is_in_group('player') : 
		return
	
	_toggle_transparent(true)

func _handle_body_exited(body : Node3D) :
	
	if not body.is_in_group('player') : 
		return
	
	_toggle_transparent(false)


func _toggle_transparent(toggle_value : bool) :
	
	if toggle_value : 
		for transparency_mesh : MeshInstance3D in transparency_meshes : 	
			transparency_mesh.transparency = transparency_level
	
	else : 
		for transparency_mesh : MeshInstance3D in transparency_meshes : 	
			transparency_mesh.transparency = 0.0
	
	
