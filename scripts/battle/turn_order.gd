class_name TurnOrder
extends RefCounted
## Kolejność ruchów w rundzie: najpierw żywi bohaterowie, potem żywe potwory. Według niej Battle prowadzi
## rundę i rysuje kolejkę tur (TurnOrderBar), więc kolejność jest tylko tutaj.


static func round(party: Array[Battler], enemies: Array[Battler]) -> Array[Battler]:
	var result: Array[Battler] = []
	for b in party + enemies:
		if b.is_alive():
			result.append(b)
	return result
