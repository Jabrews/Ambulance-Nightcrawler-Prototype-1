extends Node

# components
@onready var left_tire_mark_spawn_pos: Node3D = $"../../../../WheelSpawnPos/LeftSpawnPos"
@onready var right_tire_mark_spawn_pos: Node3D = $"../../../../WheelSpawnPos/RightSpawnPos"

@onready var tire_mark_parent_node: Node = $TireMarkParentNode
@onready var parent_player: CharacterBody3D = $"../../../.."

# scenes
const TIRE_MARK_PS: PackedScene = preload(
	"res://scenes/characters/player/tire_mark_decal.tscn"
)

# spawn config
@export var spawn_interval: float = 0.016

# blue tire mark config
@export var blue_tire_mark_texture: Texture2D = preload("res://models/characters/test_ambulance/tire_mark/tire_mark_boost.png")
@export var blue_emission_energy: float = 2.0

var spawn_elapsed: float = 0.0
var spawning_tire_marks: bool = false


func update_tire_marks(
	enabled: bool,
	blue_marks: bool,
	delta: float
) -> void:
	
	# dont allow blue mark if boost maxed out	
	if GLPlayerBus.player_boost == 100 : 
		blue_marks = false
	

	if not enabled:
		spawning_tire_marks = false
		spawn_elapsed = 0.0
		return

	if not spawning_tire_marks:
		spawning_tire_marks = true

		_spawn_tire_mark(left_tire_mark_spawn_pos, blue_marks)
		_spawn_tire_mark(right_tire_mark_spawn_pos, blue_marks)

		return

	spawn_elapsed += delta

	if spawn_elapsed < spawn_interval:
		return

	spawn_elapsed = fmod(
		spawn_elapsed,
		maxf(spawn_interval, 0.001)
	)

	_spawn_tire_mark(left_tire_mark_spawn_pos, blue_marks)
	_spawn_tire_mark(right_tire_mark_spawn_pos, blue_marks)


func _spawn_tire_mark(
	spawn_pos: Node3D,
	blue_mark: bool
) -> void:

	var mark := TIRE_MARK_PS.instantiate() as Decal

	mark.top_level = true

	tire_mark_parent_node.add_child(mark)

	# blue tire mark appearance
	if blue_mark and blue_tire_mark_texture:
		mark.texture_albedo = blue_tire_mark_texture
		mark.texture_emission = blue_tire_mark_texture
		mark.emission_energy = blue_emission_energy
		mark.modulate = Color.WHITE

	# rotation
	var car_back := parent_player.global_transform.basis.z
	var car_yaw := atan2(car_back.x, car_back.z)

	mark.global_basis = mark.global_basis.rotated(
		Vector3.UP,
		car_yaw
	)

	# position
	mark.global_position = Vector3(
		spawn_pos.global_position.x,
		0.0,
		spawn_pos.global_position.z
	)
