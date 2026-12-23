class_name Inn
extends Trader
## Karczma: płatny odpoczynek, po którym cała drużyna ma pełne HP i SP (dane w data/traders/*.tres).

@export var rest_price := 0


func offers(party: Array[Battler], _inventory: Inventory) -> Array[Offer]:
	return [RestOffer.new(rest_price, party)] as Array[Offer]
