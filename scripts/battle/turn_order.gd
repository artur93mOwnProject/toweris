class_name TurnOrder
extends RefCounted
## Kolejność ruchów w rundzie: najpierw żywi bohaterowie, potem żywe potwory (jak w Battle._run).


static func round(party: Array[Battler], enemies: Array[Battler]) -> Array[Battler]:
	var result: Array[Battler] = []
	for b in party + enemies:
		if b.is_alive():
			result.append(b)
	return result
