extends Node

# components
@onready var point_firework_parent: Node = $PointFireworkParent
@onready var point_firework_p_s: PackedScene = preload("res://scenes/game/point_firework_manager/point_firework.tscn")

# spawn config
@export_group("spawn config")
@export var min_spawn_distance: float = 3.0
@export var max_spawn_distance: float = 7.0
@export var spawn_box_width: float = 6.0
@export var spawn_height: float = 1.0


func _ready() -> void:
	GLPointFireworkManagerBus.connect(
		"spawn_firework",
		_handle_spawn_firework
	)


func _handle_spawn_firework(
	emitter_global_pos: Vector3,
	amount: int
) -> void:

	var player_global_pos: Vector3 = GLPlayerBus.player_refrence.global_position

	var spawn_position: Vector3 = get_across_spawn_position(
		player_global_pos,
		emitter_global_pos
	)

	# create firework instance
	var firework_instance: Node3D = point_firework_p_s.instantiate()

	point_firework_parent.add_child(firework_instance)

	firework_instance.global_position = spawn_position
	firework_instance._start(amount)


func get_across_spawn_position(
	player_global_pos: Vector3,
	emitter_global_pos: Vector3
) -> Vector3:

	# direction away from player
	var away_direction := emitter_global_pos - player_global_pos
	away_direction.y = 0.0

	# fallback if player and emitter overlap
	if away_direction.is_zero_approx():
		away_direction = Vector3.FORWARD.rotated(
			Vector3.UP, randf() * TAU
		)

	away_direction = away_direction.normalized()

	# perpendicular direction
	var side_direction := Vector3(
		-away_direction.z,
		0.0,
		away_direction.x
	)

	# random position within spawn box
	var forward_offset := randf_range(
		min_spawn_distance,
		max_spawn_distance
	)

	var side_offset := randf_range(
		-spawn_box_width / 2.0,
		spawn_box_width / 2.0
	)

	var spawn_position := (
		emitter_global_pos
		+ away_direction * forward_offset
		+ side_direction * side_offset
	)

	spawn_position.y += spawn_height

	return spawn_position
