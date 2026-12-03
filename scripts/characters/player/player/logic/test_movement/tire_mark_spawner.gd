extends Node

# components
@onready var spawn_mark_delay_timer : Timer = $SpawnMarkDelay
@onready var left_tire_mark_spawn_pos : Node3D = $"../../../WheelSpawnPos/LeftSpawnPos"
@onready var right_tire_mark_spawn_pos : Node3D =$"../../../WheelSpawnPos/RightSpawnPos"
@onready var tire_mark_ps : PackedScene = preload("res://scenes/characters/player/tire_mark_decal.tscn")
@onready var tire_mark_parent_node : Node = $TireMarkParentNode
@onready var parent_player : CharacterBody3D = $"../../.."

@export var speed_threshold: float = 50.0
@export var side_pressure_threshold: float = 30.0
@export var pressure_build_rate: float = 100.0

var left_pressure: float = 0.0
var right_pressure: float = 0.0
var spawning_tire_marks: bool = false

func _ready() -> void:
	spawn_mark_delay_timer.connect('timeout', _handle_spawn_mark_delay_timeout)
	
func update_tire_marks(ground_speed: float, delta: float) -> void:
	
	# what is ground speed ? 
	# uses char velocity but converts to one number so it doesnt have to deal with moving straight, reversing, or sliding sideways.
	# sqrt(30² + 40²) = 50.
	
	# make sure we reach speed threshold
	# ground speed if 
	if ground_speed < speed_threshold:
		left_pressure = 0.0
		right_pressure = 0.0
		toggle_spawn_tire_marks(false)
		return

	var steering := Input.get_axis("left", "right")
	var pressure_step := pressure_build_rate * delta

	# if we're going right (-1.0)
	if steering < 0.0:
		left_pressure = minf(
			left_pressure + absf(steering) * pressure_step,
			side_pressure_threshold
		)
		right_pressure = 0.0
		
	# if we're going right (1.0)
	elif steering > 0.0:
		right_pressure = minf(
			right_pressure + steering * pressure_step,
			side_pressure_threshold
		)
		left_pressure = 0.0
		
	# neither left or right
	else:
		left_pressure = 0.0
		right_pressure = 0.0

#	# evaulate if they reached threshold
	var should_spawn := (
		left_pressure >= side_pressure_threshold
		or right_pressure >= side_pressure_threshold
	)
	toggle_spawn_tire_marks(should_spawn)


func toggle_spawn_tire_marks(toggle_value: bool) -> void:
	if spawning_tire_marks == toggle_value:
		return

	spawning_tire_marks = toggle_value

	if spawning_tire_marks:
		if spawn_mark_delay_timer.is_stopped() : 
			spawn_mark_delay_timer.start()
	else : 
		spawn_mark_delay_timer.stop()
		
func _handle_spawn_mark_delay_timeout() -> void:
	_spawn_tire_mark(left_tire_mark_spawn_pos)
	_spawn_tire_mark(right_tire_mark_spawn_pos)



func _spawn_tire_mark(spawn_pos: Node3D) -> void:
	var mark := tire_mark_ps.instantiate() as Decal
	mark.top_level = true
	tire_mark_parent_node.add_child(mark)

	var car_back := parent_player.global_transform.basis.z
	var car_yaw := atan2(car_back.x, car_back.z)

	mark.global_basis = mark.global_basis.rotated(Vector3.UP, car_yaw)
	mark.global_position = Vector3(spawn_pos.global_position.x, 0, spawn_pos.global_position.z)
