class_name CrownLeaves
extends CPUParticles2D
## Liście i płatki z korony Hanataki, której nie widać za chmurami: opadają wokół pnia.
## Działa tylko, gdy pień jest w pobliżu kadru.

const RANGE := 460.0  ## dalej od środka kadru nic nie spada

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	emitting = camera != null and camera.get_screen_center_position().distance_to(global_position) < RANGE
