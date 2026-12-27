extends Node3D
## Starts every particle node below it once and removes itself when the longest one is over.


func _ready() -> void:
	var longest := 0.0
	for particles: GPUParticles3D in get_children():
		particles.emitting = true
		longest = maxf(longest, particles.lifetime)
	get_tree().create_timer(longest + 0.1).timeout.connect(queue_free)
