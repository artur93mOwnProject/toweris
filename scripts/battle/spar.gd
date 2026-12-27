class_name Spar
extends RefCounted
## Walka na próbę (Monster.spar, bez sceny, do testów): przegrana nic nie kosztuje. Nie ma kary ani powrotu do zapisu,
## a po walce drużyna odzyskuje siły i to, co w niej zużyła.

var _bag: Inventory
var _before: Array[Item] = []


func _init(bag: Inventory) -> void:
	_bag = bag
	_before = bag.items.duplicate()


## Koniec próby: pełne HP i SP oraz zużyte przedmioty z powrotem. Ekwipunek zmieniony w walce zostaje zmieniony.
func settle(party: Array[Battler]) -> void:
	for member in party:
		member.heal_full()
	var checked: Array[Item] = []
	for item in _before:
		if checked.has(item) or not _is_spent_in_battle(item):
			continue
		checked.append(item)
		for i in _before.count(item) - _bag.count(item):
			_bag.add(item)


static func _is_spent_in_battle(item: Item) -> bool:
	return item.is_usable() or item.is_throwable()
