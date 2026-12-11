extends Node

# components
@onready var total_points_label : Label = $TotalPointsLabel
@onready var total_points_background_label : Label = $TotalBackgroundLabel

var cached_total_points : int = 0

func _ready() -> void:
	total_points_label.material = total_points_label.material.duplicate()
	total_points_background_label.material = total_points_background_label.material.duplicate()
	
func _process(delta: float) -> void: 
	if Input.is_action_just_pressed('debug_1') :
		pass
	if Input.is_action_just_pressed('debug_2') :
		pass
	
	
func _recieve_points(amount : int) :
	
	# setting color + or -
	if amount <= 0 : 	
		set_total_points_label_color('subtract')
	else :
		set_total_points_label_color('addition')
	
	GLGameManager.total_points += amount
	
	
	
func set_total_points_label_color(type : String) :
	
	var color : Color
	
	match  type : 
		'subtract' :
			color = Color.RED
		'addition' : 
			color = Color.LAWN_GREEN
		'default' : 
			color = Color('ff6ba6')
		_ : 
			push_error('unable to find type : ', type)
			color = Color.RED
	
	total_points_label.material.set_shader_parameter('text_color', color)
	
	
	
	
