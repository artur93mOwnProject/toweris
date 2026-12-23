class_name Shop
extends Trader
## Sklep: lista towarów z cenami.

@export var entries: Array[ShopEntry] = []


func offers(_party: Array[Battler], inventory: Inventory) -> Array[Offer]:
	var result: Array[Offer] = []
	for entry in entries:
		result.append(ItemOffer.new(entry.item, entry.price, inventory))
	return result
