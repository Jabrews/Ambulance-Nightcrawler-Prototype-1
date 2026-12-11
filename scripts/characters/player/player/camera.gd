extends Camera3D

@export var shake_step_time: float = 0.04
@export var shake_steps: int = 8

var shake_tween: Tween
var org_x_pos: float
var org_z_pos: float


func _ready() -> void:
	GLPlayerBus.connect(
		"apply_camera_shake",
		_handle_apply_camera_shake
	)


func _handle_apply_camera_shake(shake_amount: int) -> void:
	
	if GLPlayerBus.player_is_boosting : 
		return

	# Prevent overlapping shakes and position drift
	if shake_tween and shake_tween.is_valid():
		shake_tween.kill()
	else:
		org_x_pos = position.x
		org_z_pos = position.z

	# Create shake tween
	shake_tween = create_tween()
	shake_tween.set_trans(Tween.TRANS_SINE)
	shake_tween.set_ease(Tween.EASE_IN_OUT)

	for i in range(shake_steps):

		# Gradually decrease shake intensity
		var intensity: float = float(shake_amount) * (
			1.0 - float(i) / shake_steps
		)

		var random_x := randf_range(-intensity, intensity)
		var random_z := randf_range(-intensity, intensity)

		shake_tween.tween_property(
			self,
			"position:x",
			org_x_pos + random_x,
			shake_step_time
		)

		shake_tween.parallel().tween_property(
			self,
			"position:z",
			org_z_pos + random_z,
			shake_step_time
		)

	# Return to original position
	shake_tween.tween_property(
		self,
		"position:x",
		org_x_pos,
		shake_step_time
	)

	shake_tween.parallel().tween_property(
		self,
		"position:z",
		org_z_pos,
		shake_step_time
	)
