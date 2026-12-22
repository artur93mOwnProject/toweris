class_name Trader
extends Resource
## Ktoś, u kogo wydaje się złoto (dane w data/traders/*.tres): sklep (Shop) albo nauczyciel (Teacher).
## Rozmowa z nim otwiera okno ofert (TalkRule.trader).

@export var title := ""  ## klucz tytułu okna, np. SHOP_TITLE


## Pozycje okna dla kupującego `buyer`; kupione rzeczy trafiają do `inventory`.
func offers(_buyer: Battler, _inventory: Inventory) -> Array[Offer]:
	return []
