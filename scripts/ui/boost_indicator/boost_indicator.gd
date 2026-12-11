extends Node

# components
@onready var show_increase_delay_timer: Timer = $ShowIncreaseDelay

# visual components
@onready var percant_labels: Array[Label] = [
	$InactivePercantParent/PercantLabel, $IncreasingPercantParent/PercantLabel
]

@onready var circle_bar: TextureRect = $CircleBar

# parent components
@onready var inactive_parent: VBoxContainer = $InactivePercantParent
@onready var increasing_parent: HBoxContainer = $IncreasingPercantParent
@onready var boost_ready_parent: VBoxContainer = $BoostReadyParent

# config
@export var show_increase_delay: float = 0.5

var cached_boost: int = 0


func _ready() -> void:
	GLBoostIndicatorBus.connect(
		"refresh_boost_indicator",
		_handle_refresh_boost_indicator
	)

	show_increase_delay_timer.one_shot = true
	show_increase_delay_timer.connect(
		"timeout",
		show_increase_delay_timeout
	)

	cached_boost = GLPlayerBus.player_boost

	refresh_visuals()


func _handle_refresh_boost_indicator() -> void:
	var boost_value: int = GLPlayerBus.player_boost

	if boost_value >= 100:
		show_increase_delay_timer.stop()

	elif boost_value > cached_boost:
		show_increase_delay_timer.start(show_increase_delay)

	elif boost_value < cached_boost:
		show_increase_delay_timer.stop()

	cached_boost = boost_value

	refresh_visuals()


func refresh_visuals() -> void:
	var boost_ready: bool = cached_boost >= 100
	var boost_increasing: bool = (
		not show_increase_delay_timer.is_stopped()
		and not boost_ready
	)

	# update percentage labels
	for label in percant_labels:
		label.text = str(cached_boost) + "%"

	# update circle bar
	circle_bar.material.set_shader_parameter(
		"fill_amount",
		clampf(cached_boost / 100.0, 0.0, 1.0)
	)

	circle_bar.material.set_shader_parameter(
		"flash",
		boost_ready
	)

	# update visual states
	inactive_parent.visible = not boost_ready and not boost_increasing
	increasing_parent.visible = boost_increasing
	boost_ready_parent.visible = boost_ready


func show_increase_delay_timeout() -> void:
	refresh_visuals()
