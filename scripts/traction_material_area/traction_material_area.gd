extends Area3D

@export var material_type : String = 'side_walk'


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	#body_exited.connect(_on_body_exited)

func _on_body_entered(body : Node3D) :
	if body.is_in_group('player') : 	
		GLPlayerBus.emit_signal('player_entered_material', material_type)
	
#func _on_body_exited(body : Node3D) : 
	#pass
