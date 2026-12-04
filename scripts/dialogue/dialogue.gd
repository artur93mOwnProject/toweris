class_name Dialogue
extends Resource
## Rozmowa lub narracja: kwestie wyświetlane po kolei (dane w data/dialogues/*.tres).

@export var lines: Array[DialogueLine] = []


func is_empty() -> bool:
	return lines.is_empty()
