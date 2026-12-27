class_name SceneActor
extends Fighter
## Postać w scence: stoi i chodzi, gdy scenka każe (run_to, face), bez wejścia od gracza i bez kratek.


func _ready() -> void:
	_look = frames
	_start_walk_cycle()
	_stand()
