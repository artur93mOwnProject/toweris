class_name PartyRoster
extends RefCounted
## Kto dołącza do drużyny (bez sceny, do testów). Game pyta o to po każdej nowej fladze, a mapa po utworzeniu
## drużyny, więc wystarczy ustawić flagę towarzysza (Companion.join_flag): w rozmowie, w scence albo w starcie dev.


## Dodaje do `party` towarzyszy z ustawioną flagą, których jeszcze w niej nie ma; zwraca nowych.
## Pusta drużyna (przed pierwszą mapą) czeka. `has_flag`: (flag: String) -> bool.
static func gather(party: Array[Battler], companions: Array[Companion], has_flag: Callable) -> Array[Battler]:
	var joined: Array[Battler] = []
	if party.is_empty():
		return joined
	for companion in companions:
		if party.size() >= Battle.MAX_PARTY or not has_flag.call(companion.join_flag) or _is_in(party, companion.stats):
			continue
		var member := companion.recruit(party[0])
		party.append(member)
		joined.append(member)
	return joined


static func _is_in(party: Array[Battler], stats: BattlerStats) -> bool:
	return party.any(func(member: Battler) -> bool: return member.stats == stats)
