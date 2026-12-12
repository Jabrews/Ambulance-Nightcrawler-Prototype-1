extends Node3D

# components
@onready var total_points_label: Label = $SubViewport/Parent/TotalPointsLabel
@onready var label_screen_sprite: Sprite3D = $LabelScreenSprite
@onready var firework_anim_rect : TextureRect = $SubViewport/Parent/FireworkAnimRect

# movement config
@export var float_height: float = 3.0
@export var float_duration: float = 0.8
@export var fade_duration: float = 0.3

# color config
@export var addition_color: Color = Color.LAWN_GREEN
@export var subtract_color: Color = Color.RED

var float_tween: Tween


func _ready() -> void:
	total_points_label.material = total_points_label.material.duplicate()
	label_screen_sprite.modulate.a = 0.0


func _start(amount: int) -> void:
	if float_tween:
		float_tween.kill()
	
	# set color and text
	if amount > 0:
		total_points_label.material.set_shader_parameter(
			"text_color", addition_color
		)

		total_points_label.text = "+" + str(amount)

	else:
		total_points_label.material.set_shader_parameter(
			"text_color", subtract_color
		)
		firework_anim_rect.visible = false

		total_points_label.text = str(amount)

	# show sprite
	label_screen_sprite.modulate.a = 1.0

	# float upwards
	float_tween = create_tween()

	float_tween.tween_property(
		self,
		"global_position:y",
		global_position.y + float_height,
		float_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# fade out
	float_tween.tween_property(
		label_screen_sprite,
		"modulate:a",
		0.0,
		fade_duration
	)

	# destroy instance
	float_tween.tween_callback(queue_free)
