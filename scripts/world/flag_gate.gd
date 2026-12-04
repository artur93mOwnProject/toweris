class_name FlagGate
extends RefCounted
## Warunek z flag fabularnych: spełniony, gdy flaga `requires` jest ustawiona (pusta = nie trzeba)
## i flaga `blocks` nie jest ustawiona (pusta = nic nie blokuje).
## Np. King Slime jest na mapie od pojawienia się (requires) do pokonania (blocks).

var requires: String
var blocks: String


func _init(requires_flag := "", blocks_flag := "") -> void:
	requires = requires_flag
	blocks = blocks_flag


## `has_flag`: funkcja (flag: String) -> bool, w grze Game.has_flag.
func is_open(has_flag: Callable) -> bool:
	if not requires.is_empty() and not has_flag.call(requires):
		return false
	return blocks.is_empty() or not has_flag.call(blocks)
