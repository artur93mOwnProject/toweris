class_name AmberMirror
extends SwitchObject
## Bryła bursztynu na obrotowej podstawie: odbija promień latarni sygnałowej (LightField).

@export var starts_slash := false  ## początkowe ustawienie: „/” zamiast „\”


func _ready() -> void:
	super()
	add_to_group(PuzzleMap.MIRRORS)


func is_slash() -> bool:
	return is_switched() != starts_slash


## Grafika jest narysowana jak „/”, a odbita jak „\”.
func _refresh() -> void:
	($Sprite as Sprite2D).flip_h = not is_slash()
