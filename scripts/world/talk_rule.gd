class_name TalkRule
extends Resource
## Jedna możliwa rozmowa z postacią albo obiektem: dialog pokazywany, gdy flagi fabularne pasują do warunków.
## Po rozmowie może ustawić flagę (np. „zadanie przyjęte”), żeby następnym razem było co innego,
## i dać przedmiot do plecaka (np. siekierę z pieńka).

@export var requires_flags: Array[String] = []  ## wszystkie muszą być ustawione
@export var missing_flags: Array[String] = []  ## żadna nie może być ustawiona
@export var dialogue: Dialogue
@export var sets_flag := ""  ## ustawiana po rozmowie; pusta = nic
@export var gives_item: Item  ## trafia do plecaka po rozmowie; puste = nic


## Czy rozmowa pasuje; `has_flag` to funkcja (flaga: String) -> bool, np. Game.has_flag.
func applies(has_flag: Callable) -> bool:
	for flag in requires_flags:
		if not has_flag.call(flag):
			return false
	for flag in missing_flags:
		if has_flag.call(flag):
			return false
	return true
