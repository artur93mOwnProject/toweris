class_name Dialogue
extends Resource
## Rozmowa lub narracja: kwestie wyświetlane po kolei (dane w data/dialogues/*.tres).

@export var lines: Array[DialogueLine] = []
@export var choices: Array[DialogueChoice] = []  ## odpowiedzi gracza po ostatniej kwestii; puste = brak wyboru


func is_empty() -> bool:
	return lines.is_empty()
