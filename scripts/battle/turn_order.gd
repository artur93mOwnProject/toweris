class_name TurnOrder
extends RefCounted
## Kolejność ruchów w rundzie: żywi walczący od najszybszego (Szybkość); przy remisie bohaterowie przed
## potworami, a dalej kolejność na polu walki. Według niej Battle prowadzi rundę i rysuje kolejkę tur
## (TurnOrderBar), więc kolejność jest tylko tutaj.


static func round(party: Array[Battler], enemies: Array[Battler]) -> Array[Battler]:
	var result: Array[Battler] = []
	for b in party + enemies:
		if b.is_alive():
			result.append(b)
	# sort_custom nie jest stabilny, więc remis rozstrzyga miejsce na liście startowej
	var place := {}
	for i in result.size():
		place[result[i]] = i
	result.sort_custom(func(a: Battler, b: Battler) -> bool:
		return a.speed() > b.speed() or (a.speed() == b.speed() and place[a] < place[b]))
	return result
