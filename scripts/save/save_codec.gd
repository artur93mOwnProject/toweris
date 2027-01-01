class_name SaveCodec
extends RefCounted
## Zamienia zapis gry na proste dane (JSON) i z powrotem. Odczyt najpierw sprawdza całość:
## albo oddaje kompletny zapis, albo null, nigdy połowę stanu.
## Nowe rzeczy w stanie gry (np. dziennik zadań) dopisuj w encode() i decode(), a zmianę układu
## istniejących pól oznacz wyższym VERSION.

const VERSION := 1
const DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]


static func encode(data: SaveData) -> Dictionary:
	var items: Array[String] = []
	for item in data.inventory.items:
		var id := SaveAssets.id_of(item, SaveAssets.ITEMS)
		if not id.is_empty():
			items.append(id)
	return {
		"version": VERSION,
		"saved_at": data.saved_at,
		"map": SaveAssets.map_id(data.map),
		"cell": _from_cell(data.cell),
		"facing": _from_cell(data.facing),
		"party": data.party.map(BattlerCodec.encode),
		"items": items,
		"gold": data.wallet.gold,
		"flags": data.flags.keys(),
		"bestiary": _encode_bestiary(data.bestiary),
		"world_visits": data.world_visits.map(_from_cell),
	}


## Zapis z danych pliku; null, gdy są niepełne, uszkodzone albo z innej wersji formatu.
static func decode(source: Dictionary) -> SaveData:
	var fields := SaveFields.new(source)
	if fields.whole("version") != VERSION:
		return null
	var data := SaveData.new()
	data.saved_at = fields.number("saved_at")
	data.map = SaveAssets.map_path(fields.text("map"))
	data.cell = fields.cell("cell")
	data.facing = fields.cell("facing")
	for entry: Variant in fields.list("party"):
		var hero := BattlerCodec.decode(entry, data.inventory)
		if hero == null:
			return null
		data.party.append(hero)
	for id in fields.texts("items"):
		var item := SaveAssets.item(id)
		if item:
			data.inventory.add(item)
	data.wallet.add(fields.whole("gold"))
	for flag in fields.texts("flags"):
		data.flags[flag] = true
	if not _decode_bestiary(fields.table("bestiary"), data.bestiary):
		return null
	for entry: Variant in fields.list("world_visits"):
		data.world_visits.append(fields.to_cell(entry))
	if fields.failed or data.map.is_empty() or data.party.is_empty() or not DIRECTIONS.has(data.facing):
		return null
	if not data.party.any(func(hero: Battler) -> bool: return hero.is_alive()):
		return null
	return data


## Numer wersji pliku; 0 = to nie jest zapis gry.
static func version_of(source: Dictionary) -> int:
	return SaveFields.new(source).whole("version")


static func _encode_bestiary(bestiary: Bestiary) -> Dictionary:
	var result := {}
	var kinds := Element.Kind.keys()
	for path: String in bestiary.monsters():
		var elements := bestiary.known_elements(path)
		result[path.get_file().get_basename()] = elements.map(func(kind: int) -> String: return kinds[kind])
	return result


static func _decode_bestiary(source: Dictionary, bestiary: Bestiary) -> bool:
	var fields := SaveFields.new(source)
	for id: Variant in source:
		var elements := fields.texts(str(id))
		var stats := SaveAssets.battler(str(id))
		if stats:
			bestiary.see(stats)
		for element in elements:
			if stats and Element.Kind.has(element):
				bestiary.reveal(stats, Element.Kind[element])
	return not fields.failed


static func _from_cell(cell: Vector2i) -> Array[int]:
	return [cell.x, cell.y]
