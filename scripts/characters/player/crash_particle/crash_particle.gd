extends GPUParticles3D

func _ready() -> void:
	
	top_level = true
	
	emitting = true
	
	await self.finished
	
	queue_free()
	
