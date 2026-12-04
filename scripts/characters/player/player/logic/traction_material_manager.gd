extends Node

# Components
@onready var parent_player: CharacterBody3D = $"../.."
@onready var parent_test_movement: Node = $"../TestMovement"
@onready var material_refresh_timer: Timer = $MaterialRefreshTimer

var current_material: String = "road"

# Default movement values
var DEFAULT_MAX_SPEED: float
var DEFAULT_ACCELERATION: float

# material scale
@export_group("scale")
@export var road_scale: float = 1.0
@export var side_walk_scale: float = 1.05
@export var building_line_scale: float = 1.1

# material max speed
@export_group("max speed")
@export var road_max_speed: float = 0.0
@export var side_walk_max_speed: float = 0.0
@export var building_line_max_speed: float = 70.0

# material acceleration
@export_group("acceleration")
@export var road_acceleration: float = 0.0
@export var side_walk_acceleration: float = 0.0
@export var building_line_acceleration: float = 10.0

# material error detection
@export_group("material detection")
@export var material_refresh_delay: float = 0.5
@export var material_collision_layer: int = 2

var refreshing_collision: bool = false

# scaling
@export_group("scaling animation")
@export var scale_duration: float = 0.15

var scale_tween: Tween


func _ready() -> void:
	# Capture original movement values
	DEFAULT_MAX_SPEED = parent_test_movement.max_speed
	DEFAULT_ACCELERATION = parent_test_movement.acceleration

	# Connect material signals
	GLPlayerBus.connect(
		"player_entered_material",
		_handle_player_entered_material
	)

	GLPlayerBus.connect(
		"player_exited_material",
		_handle_player_exited_material
	)

	# Set up refresh timer
	material_refresh_timer.one_shot = true
	material_refresh_timer.wait_time = material_refresh_delay
	material_refresh_timer.timeout.connect(_refresh_collision_layer)

	# Apply initial material settings
	_apply_material_settings(current_material)


func _handle_player_entered_material(new_material_type: String) -> void:
	if new_material_type not in ["road", "side_walk", "building_line"]:
		return

	material_refresh_timer.stop()

	if new_material_type == current_material:
		return

	current_material = new_material_type

	_apply_material_settings(current_material)


func _apply_material_settings(material_type: String) -> void:
	var target_scale: float
	var target_max_speed: float
	var target_acceleration: float

	match material_type:
		"road":
			target_scale = road_scale
			target_max_speed = road_max_speed
			target_acceleration = road_acceleration

		"side_walk":
			target_scale = side_walk_scale
			target_max_speed = side_walk_max_speed
			target_acceleration = side_walk_acceleration

		"building_line":
			target_scale = building_line_scale
			target_max_speed = building_line_max_speed
			target_acceleration = building_line_acceleration

		_:
			return

	# Apply default values if no override exists
	if target_max_speed == 0.0:
		target_max_speed = DEFAULT_MAX_SPEED

	if target_acceleration == 0.0:
		target_acceleration = DEFAULT_ACCELERATION

	# Apply movement settings
	parent_test_movement.max_speed = target_max_speed
	parent_test_movement.acceleration = target_acceleration

	# Apply visual settings
	_update_player_scale(target_scale)


func _handle_player_exited_material(material_type: String) -> void:
	if refreshing_collision:
		return

	if material_type != current_material:
		return

	material_refresh_timer.start()


func _refresh_collision_layer() -> void:
	if refreshing_collision:
		return

	refreshing_collision = true

	parent_player.set_collision_layer_value(
		material_collision_layer, false
	)

	await get_tree().physics_frame
	await get_tree().physics_frame

	parent_player.set_collision_layer_value(
		material_collision_layer, true
	)

	refreshing_collision = false


func _update_player_scale(target_scale: float) -> void:
	if scale_tween and scale_tween.is_valid():
		scale_tween.kill()

	scale_tween = create_tween()
	scale_tween.set_trans(Tween.TRANS_QUAD)
	scale_tween.set_ease(Tween.EASE_OUT)

	scale_tween.tween_property(
		parent_player,
		"scale",
		Vector3.ONE * target_scale,
		scale_duration
	)
