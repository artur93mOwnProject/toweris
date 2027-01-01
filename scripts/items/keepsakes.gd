class_name Keepsakes
extends RefCounted
## Pamiątki (Item.keepsake): leżą w plecaku i nie zajmują miejsca na ciele, a ich stała premia należy do pierwszego
## bohatera. Zawsze liczone z plecaka, więc nie ma ich osobno w zapisie gry.


## Przekazuje pierwszemu bohaterowi premie pamiątek z plecaka; dwie takie same liczą się raz.
static func hand_out(party: Array[Battler], inventory: Inventory) -> void:
	if not party.is_empty():
		party[0].equipment.keepsakes = inventory.unique().filter(func(item: Item) -> bool: return item.keepsake)
