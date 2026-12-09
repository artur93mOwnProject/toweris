class_name PartyPicker
extends RefCounted
## Która postać drużyny jest pokazana w menu (karta Bohatera, później Ekwipunek). Przełączanie
## z zawijaniem; przy jednej postaci przełączać nie ma czego.

var _members: Array[Battler]
var _cursor := MenuCursor.new()


func _init(members: Array[Battler], start := 0) -> void:
	_members = members
	_cursor.count = members.size()
	_cursor.index = clampi(start, 0, maxi(members.size() - 1, 0))


## Pokazana postać; null przy pustej drużynie.
func current() -> Battler:
	return _members[_cursor.index] if not _members.is_empty() else null


func index() -> int:
	return _cursor.index


func can_switch() -> bool:
	return _members.size() > 1


## Przechodzi o `delta` postaci (z zawijaniem); false, gdy nie ma na kogo przełączyć.
func step(delta: int) -> bool:
	if not can_switch() or delta == 0:
		return false
	_cursor.move(delta)
	return true
