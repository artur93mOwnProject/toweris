class_name Bestiary
extends RefCounted
## Co drużyna wie o potworach (bez sceny, do testów): które żywioły już wypróbowała na danym rodzaju
## potwora. Słabość albo odporność widać przy wyborze celu dopiero, gdy jest odkryta (pierwsze trafienie
## tym żywiołem; później też wpis z bestiariusza na Karcie Cruxera). Rodzaj potwora = jego BattlerStats.

var _known := {}  # klucz rodzaju potwora -> Array[Element.Kind] odkrytych żywiołów


## Potwór stanął do walki: ma już wpis, choć nic o nim nie wiadomo.
func see(stats: BattlerStats) -> void:
	_known.get_or_add(_key(stats), [])


func reveal(stats: BattlerStats, element: Element.Kind) -> void:
	if element == Element.Kind.NONE:
		return
	var known: Array = _known.get_or_add(_key(stats), [])
	if not known.has(element):
		known.append(element)


func knows(stats: BattlerStats, element: Element.Kind) -> bool:
	return _known.get(_key(stats), []).has(element)


## Rodzaje potworów, które drużyna widziała w walce (klucze: ścieżki ich statystyk), do zapisu gry.
func monsters() -> Array:
	return _known.keys()


## Odkryte żywioły (Element.Kind) dla klucza z monsters().
func known_elements(monster: String) -> Array:
	return _known.get(monster, []).duplicate()


## Podpowiedź przy wyborze celu: słabość albo odporność, jeśli odkryta; inaczej NORMAL (nic nie widać).
func hint(stats: BattlerStats, element: Element.Kind) -> Element.Affinity:
	return Element.affinity(stats, element) if knows(stats, element) else Element.Affinity.NORMAL


## Rodzaj potwora: plik statystyk (wszystkie slime'y to jeden wpis), a bez pliku nazwa.
func _key(stats: BattlerStats) -> String:
	return stats.resource_path if stats.resource_path != "" else stats.display_name
