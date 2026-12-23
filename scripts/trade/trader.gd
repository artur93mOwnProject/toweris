class_name Trader
extends Resource
## Ktoś, u kogo wydaje się złoto (dane w data/traders/*.tres): sklep (Shop), nauczyciel (Teacher) albo karczma (Inn).
## Rozmowa z nim otwiera okno ofert (TalkRule.trader).

@export var title := ""  ## klucz tytułu okna, np. SHOP_TITLE


## Pozycje okna dla drużyny `party` (kupuje jej pierwszy członek); kupione rzeczy trafiają do `inventory`.
func offers(_party: Array[Battler], _inventory: Inventory) -> Array[Offer]:
	return []
