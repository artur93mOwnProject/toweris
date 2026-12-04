class_name SceneIntro
extends Node
## Dialog odtwarzany zaraz po wejściu na mapę (np. narracja na początku lasu).
## Wystarczy dodać ten węzeł do sceny i ustawić `dialogue`.

@export var dialogue: Dialogue


func _ready() -> void:
	# Po _ready całej sceny, żeby bohater zdążył stanąć na miejscu.
	DialogueService.play.call_deferred(dialogue)
