class_name DawnLight
extends Node
## Świt na mapie w plenerze: ciepłe, niskie światło zamiast dziennego i smugi słońca bez cieni chmur. Klimat i spadające
## listki ruszają się też w pauzie świata, żeby scenka nie wyglądała jak zatrzymane zdjęcie.

const TINT := Color(1.0, 0.86, 0.72)


func _ready() -> void:
	for sibling in get_parent().get_children():
		if sibling is OutdoorAmbience:
			sibling.process_mode = Node.PROCESS_MODE_ALWAYS
			(sibling.get_node("DaylightTint") as CanvasModulate).color = TINT
			(sibling.get_node("CloudShadows") as CanvasItem).hide()
		elif sibling is CPUParticles2D:
			sibling.process_mode = Node.PROCESS_MODE_ALWAYS
