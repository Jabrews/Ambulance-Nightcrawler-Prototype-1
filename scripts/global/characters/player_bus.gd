extends Node

var player_refrence : CharacterBody3D

## traction material manager
signal player_entered_material(material_type : String)
signal player_exited_material(material_type : String)

## camera
signal apply_camera_shake(shake_amount : int)

## health
var player_health : int = 100
signal health_change_request(amount : int)
# hitting fire barrell
signal player_crash_fire_barrell()

## boost 
var player_boost : int = 0
signal toggle_increase_boost(toggle_value : bool)
var boost_increase_multiplier: float = 1.0
# for stopping normal movement
# for camera, stopping real movement
var player_is_boosting : bool = false
signal toggle_player_initated_boost(toggle_value : bool) 



## movement froze
# happens during death
var freeze_movement : bool = false
