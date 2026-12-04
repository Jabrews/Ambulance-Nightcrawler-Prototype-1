extends Node

# components
@onready var spawn_mark_duration: Timer = $SpawnMarkDuration
@onready var left_tire_mark_spawn_pos: Node3D = $"../../../WheelSpawnPos/LeftSpawnPos"
@onready var right_tire_mark_spawn_pos: Node3D = $"../../../WheelSpawnPos/RightSpawnPos"
@onready var tire_mark_ps: PackedScene = preload("res://scenes/characters/player/tire_mark_decal.tscn")
@onready var tire_mark_parent_node: Node = $TireMarkParentNode
@onready var parent_player: CharacterBody3D = $"../../.."

# settings
@export var speed_threshold: float = 50.0
@export var side_pressure_threshold: float = 30.0
@export var pressure_build_rate: float = 100.0
@export var tire_mark_duration: float = 0.5

var left_pressure: float = 0.0
var right_pressure: float = 0.0

var spawning_tire_marks: bool = false
var threshold_reached: bool = false


func _ready() -> void:
	spawn_mark_duration.one_shot = true
	spawn_mark_duration.timeout.connect(_handle_spawn_duration_timeout)


func _process(_delta: float) -> void:
	if spawning_tire_marks:
		_spawn_tire_mark(left_tire_mark_spawn_pos)
		_spawn_tire_mark(right_tire_mark_spawn_pos)


func update_tire_marks(ground_speed: float, delta: float) -> void:

	# what is ground speed ? 
	# uses char velocity but converts to one number so it doesnt have to deal with moving straight, reversing, or sliding sideways.
	# sqrt(30² + 40²) = 50.
	
	# make sure we reach speed threshold
	if ground_speed < speed_threshold:
		left_pressure = 0.0
		right_pressure = 0.0
		threshold_reached = false
		return

	var steering := Input.get_axis("left", "right")
	var pressure_step := pressure_build_rate * delta

	# if we're going right (-1.0)
	if steering < 0.0:
		left_pressure = minf(left_pressure + absf(steering) * pressure_step, side_pressure_threshold)
		right_pressure = 0.0

	# if we're going left (1.0)
	elif steering > 0.0:
		right_pressure = minf(right_pressure + steering * pressure_step, side_pressure_threshold)
		left_pressure = 0.0

	# neither left or right
	else:
		left_pressure = 0.0
		right_pressure = 0.0

	# evaluate pressure threshold
	var reached := (
		left_pressure >= side_pressure_threshold
		or right_pressure >= side_pressure_threshold
	)

	# only trigger upon initially reaching the threshold
	if reached and not threshold_reached:
		# start timer to iniate spawning
		_start_spawning_tire_marks()

	threshold_reached = reached


func _start_spawning_tire_marks() -> void:
	if spawning_tire_marks:
		return

	spawning_tire_marks = true
	spawn_mark_duration.start(tire_mark_duration)


func _handle_spawn_duration_timeout() -> void:
	spawning_tire_marks = false


func _spawn_tire_mark(spawn_pos: Node3D) -> void:
	var mark := tire_mark_ps.instantiate() as Decal
	mark.top_level = true
	tire_mark_parent_node.add_child(mark)

	var car_back := parent_player.global_transform.basis.z
	var car_yaw := atan2(car_back.x, car_back.z)

	mark.global_basis = mark.global_basis.rotated(Vector3.UP, car_yaw)

	# y dont matter, its a decal so above flat plane floor
	mark.global_position = Vector3(spawn_pos.global_position.x,0, spawn_pos.global_position.z)
