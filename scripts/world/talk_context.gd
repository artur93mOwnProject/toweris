class_name TalkContext
extends RefCounted
## Stan gry, od którego zależy wybór rozmowy: flagi fabularne i założony ekwipunek.
## W grze buduje go mapa z Game; w testach podajemy własne funkcje.

var _has_flag: Callable  ## (flaga: String) -> bool
var _is_equipped: Callable  ## (przedmiot: Item) -> bool


func _init(has_flag_check: Callable, is_equipped_check: Callable = func(_item: Item) -> bool: return false) -> void:
	_has_flag = has_flag_check
	_is_equipped = is_equipped_check


func has_flag(flag: String) -> bool:
	return _has_flag.call(flag)


func is_equipped(item: Item) -> bool:
	return _is_equipped.call(item)
