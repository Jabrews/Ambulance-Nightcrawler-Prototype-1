extends Node

# components
@onready var total_points_label: Label = $TotalPointsLabel
@onready var total_points_background_label: Label = $TotalBackgroundLabel
@onready var increment_delay_timer: Timer = $IncrementDelayTimer

# points config
@export var increment_amount: int = 1

var cached_total_points: int = 0
var total_points_label_num: int = 0


func _ready() -> void:
	total_points_label.material = total_points_label.material.duplicate()
	total_points_background_label.material = total_points_background_label.material.duplicate()

	increment_delay_timer.one_shot = false
	increment_delay_timer.connect("timeout", _handle_increment_delay_timeout)

	cached_total_points = GLPointTrackerBus.total_points
	total_points_label_num = cached_total_points

	set_total_points_label_color("default")
	refresh_labels()
	
	GLPointTrackerBus.connect('recieve_points', _handle_recieve_points)


func _handle_recieve_points(amount: int) -> void:

	# update actual points
	GLPointTrackerBus.total_points += amount
	cached_total_points = GLPointTrackerBus.total_points

	# check direction of increment
	if total_points_label_num < cached_total_points:
		set_total_points_label_color("addition")

	elif total_points_label_num > cached_total_points:
		set_total_points_label_color("subtract")

	else:
		increment_delay_timer.stop()
		set_total_points_label_color("default")
		return

	# start incrementing if not already active
	if increment_delay_timer.is_stopped():
		increment_delay_timer.start()


func set_total_points_label_color(type: String) -> void:

	var color: Color

	match type:
		"subtract":
			color = Color.RED

		"addition":
			color = Color.LAWN_GREEN

		"default":
			color = Color("ff6ba6")

		_:
			push_error("Unable to find type: ", type)
			color = Color.RED

	total_points_label.material.set_shader_parameter(
		"text_color",
		color
	)


func _handle_increment_delay_timeout() -> void:

	# increment towards target points
	@warning_ignore("narrowing_conversion")
	total_points_label_num = move_toward(
		total_points_label_num,
		cached_total_points,
		maxi(increment_amount, 1)
	)

	refresh_labels()

	# end incrementing
	if total_points_label_num == cached_total_points:
		increment_delay_timer.stop()
		set_total_points_label_color("default")


func refresh_labels() -> void:
	var points_text: String = str(total_points_label_num)

	total_points_label.text = points_text
	total_points_background_label.text = points_text
