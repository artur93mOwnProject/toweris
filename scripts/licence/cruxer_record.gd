class_name CruxerRecord
extends RefCounted
## Treść Karty Cruxera bez sceny (do testów): potwory z bestiariusza, odkryte słabości i odporności, dopisek
## egzaminatora i najwyższe piętro. Ludzi, z którymi bohater walczył na próbę, na Karcie nie ma.

const SEALS := 8  ## miejsca na pieczęcie za władców pięter [?]
const NOT_MONSTERS: Array[String] = ["candidate_", "hooded", "rival", "stump", "hero", "asebi"]  ## początki nazw plików
const REMARKS: Dictionary[String, String] = {  ## flaga wyboru przy Liściu -> dopisek
	"leaf_taken": "CARD_REMARK_TAKEN", "leaf_given": "CARD_REMARK_GIVEN", "leaf_together": "CARD_REMARK_TOGETHER",
}


## Potwory na Karcie: w kolejności spotkania, bossowie na końcu.
static func monsters(bestiary: Bestiary) -> Array[BattlerStats]:
	var common: Array[BattlerStats] = []
	var bosses: Array[BattlerStats] = []
	for path: String in bestiary.monsters():
		if is_person(path) or not ResourceLoader.exists(path):
			continue
		var stats := load(path) as BattlerStats
		if stats:
			(bosses if stats.is_boss else common).append(stats)
	return common + bosses


static func is_person(path: String) -> bool:
	return NOT_MONSTERS.any(func(start: String) -> bool: return path.get_file().begins_with(start))


## Odkryte żywioły potwora, które działają na niego tak jak `affinity`.
static func found(bestiary: Bestiary, stats: BattlerStats, affinity: Element.Affinity) -> Array[Element.Kind]:
	var result: Array[Element.Kind] = []
	for element: Element.Kind in bestiary.known_elements(stats.resource_path):
		if Element.affinity(stats, element) == affinity:
			result.append(element)
	return result


## Klucz dopisku egzaminatora o tym, co bohater zrobił z Liściem; pusty, gdy nic nie zapisano.
static func remark(has_flag: Callable) -> String:
	for flag in REMARKS:
		if has_flag.call(flag):
			return REMARKS[flag]
	return ""


## Najwyższe zdobyte piętro Hanataki; wspinaczka zaczyna się w następnym rozdziale.
static func highest_floor() -> int:
	return 0
