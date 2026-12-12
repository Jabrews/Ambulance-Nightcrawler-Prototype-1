extends CharacterBody3D

func _ready() -> void:
	GLPlayerBus.player_refrence = self
