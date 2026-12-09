extends Area3D

@export var material_type : String = 'side_walk'


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _on_area_entered(area: Area3D) :
	if area.is_in_group('player_traction_material_detect') : 	
		GLPlayerBus.emit_signal('player_entered_material', material_type)
	

func _on_area_exited(area : Area3D) : 
	if area.is_in_group('player_traction_material_detect') : 	
		GLPlayerBus.emit_signal('player_exited_material', material_type)
