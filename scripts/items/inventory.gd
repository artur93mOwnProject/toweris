class_name Inventory
extends RefCounted
## Plecak drużyny: przedmioty w kolejności zdobycia (wspólne dla całej drużyny, w Game.inventory).

signal changed

var items: Array[Item] = []


func add(item: Item) -> void:
	items.append(item)
	changed.emit()


## Usuwa jedną sztukę; zwraca false, gdy jej nie było.
func remove(item: Item) -> bool:
	var i := items.find(item)
	if i == -1:
		return false
	items.remove_at(i)
	changed.emit()
	return true


func has(item: Item) -> bool:
	return items.has(item)


func count(item: Item) -> int:
	return items.count(item)


## Rodzaje przedmiotów bez powtórzeń, w kolejności zdobycia (lista w menu; sztuki liczy count()).
func unique() -> Array[Item]:
	var kinds: Array[Item] = []
	for item in items:
		if not kinds.has(item):
			kinds.append(item)
	return kinds


## Rodzaje przedmiotów do użycia (mikstury), w kolejności zdobycia.
func usable() -> Array[Item]:
	return unique().filter(func(item: Item) -> bool: return item.is_usable())


## Przedmioty, które da się założyć w danym miejscu (np. wszystkie bronie).
func for_slot(slot: Item.Slot) -> Array[Item]:
	return items.filter(func(item: Item) -> bool: return item.slot == slot)
