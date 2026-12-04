class_name SceneIntro
extends Node
## Dialog odtwarzany zaraz po wejściu na mapę (np. narracja na początku lasu).
## Wystarczy dodać ten węzeł do sceny i ustawić `dialogue`.
## Z `once_flag` dialog pokazuje się tylko za pierwszym razem (flaga zapisuje się w Game).

@export var dialogue: Dialogue
@export var once_flag := ""


func _ready() -> void:
	if not once_flag.is_empty():
		if Game.has_flag(once_flag):
			return
		Game.set_flag(once_flag)
	# Po _ready całej sceny, żeby bohater zdążył stanąć na miejscu.
	DialogueService.play.call_deferred(dialogue)
