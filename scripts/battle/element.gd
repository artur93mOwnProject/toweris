class_name Element
extends RefCounted
## Żywioły umiejętności (kanon: ogień, woda, ziemia, wiatr, błyskawica). NONE = cios bez żywiołu.
## Potwory mogą być na żywioł słabe albo odporne (BattlerStats.weak_to / resists).

enum Kind { NONE, FIRE, WATER, EARTH, WIND, LIGHTNING }
## Jak cel znosi żywioł: NORMAL zwykle, WEAK więcej obrażeń, RESIST mniej.
enum Affinity { NORMAL, WEAK, RESIST }

const NAMES := {  ## klucze tłumaczeń
	Kind.FIRE: "ELEMENT_FIRE",
	Kind.WATER: "ELEMENT_WATER",
	Kind.EARTH: "ELEMENT_EARTH",
	Kind.WIND: "ELEMENT_WIND",
	Kind.LIGHTNING: "ELEMENT_LIGHTNING",
}
const COLORS := {  ## kolor liczby obrażeń, ikony i błysku trafienia [?]; brak wpisu = bez własnego wyglądu
	Kind.FIRE: Color("ff7a2a"),
}
const INK_COLORS := {  ## kolor nazwy żywiołu na papierze (ciemniejszy, żeby dało się czytać) [?]
	Kind.FIRE: Color("c4500f"),
}
const MULTIPLIER := {  ## mnożnik obrażeń [?]
	Affinity.NORMAL: 1.0,
	Affinity.WEAK: 1.5,
	Affinity.RESIST: 0.5,
}


## Jak potwór o statystykach `stats` znosi żywioł `element`.
static func affinity(stats: BattlerStats, element: Kind) -> Affinity:
	if element == Kind.NONE:
		return Affinity.NORMAL
	if stats.weak_to.has(element):
		return Affinity.WEAK
	if stats.resists.has(element):
		return Affinity.RESIST
	return Affinity.NORMAL


## Obrażenia `damage` po słabości albo odporności; trafienie za co najmniej 1 zostaje za co najmniej 1.
static func apply(damage: int, how: Affinity) -> int:
	if damage <= 0:
		return damage
	return maxi(roundi(damage * MULTIPLIER[how]), 1)
