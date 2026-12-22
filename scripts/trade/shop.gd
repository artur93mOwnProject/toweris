class_name Shop
extends Trader
## Sklep: lista towarów z cenami.

@export var entries: Array[ShopEntry] = []


func offers(_buyer: Battler, inventory: Inventory, is_equipped: Callable) -> Array[Offer]:
	var result: Array[Offer] = []
	for entry in entries:
		result.append(ItemOffer.new(entry.item, entry.price, inventory, is_equipped))
	return result
