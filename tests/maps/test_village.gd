extends TestCase
## Wioska Erabara: dom bohatera ↔ wioska ↔ sklep i chata mieszkańców (przejścia w obie strony),
## mieszkańcy i drogowskaz mają rozmowy, wioska otwiera się po prologu.

const HOME := "res://scenes/world/home.tscn"
const VILLAGE := "res://scenes/world/village.tscn"
const SHOP := "res://scenes/world/shop.tscn"
const COTTAGE := "res://scenes/world/cottage.tscn"
const POND := "res://scenes/world/pond.tscn"
const ROCKS := "res://scenes/world/rocks.tscn"
const WORLD := "res://scenes/world/world.tscn"


func test_home_leads_to_village_after_prologue() -> void:
	var exit := _exit_to(HOME, VILLAGE)
	assert_false(exit.is_empty(), "dom ma przejście do wioski")
	assert_eq(exit["flag"], "prologue_done", "wioska otwiera się po prologu")
	assert_true(exit["has_dialogue"], "przed prologiem bohater mówi, czemu nie idzie")


func test_village_leads_back_home() -> void:
	assert_false(_exit_to(VILLAGE, HOME).is_empty(), "wioska ma przejście do domu")


func test_region_exits_work_both_ways() -> void:
	for pair: Array in [[VILLAGE, POND], [VILLAGE, WORLD], [HOME, ROCKS]]:
		var there := _exit_to(pair[0], pair[1])
		var back := _exit_to(pair[1], pair[0])
		assert_false(there.is_empty() or back.is_empty(), "%s ↔ %s" % [(pair[0] as String).get_file(), (pair[1] as String).get_file()])


func test_rocks_open_after_prologue() -> void:
	assert_eq(_exit_to(HOME, ROCKS)["flag"], "prologue_done")


func test_only_the_world_map_has_random_battles() -> void:
	for path: String in [HOME, VILLAGE, POND, ROCKS, WORLD]:
		var map := (load(path) as PackedScene).instantiate()
		var found := map.get_children().any(func(n: Node) -> bool: return n is RandomEncounters)
		assert_eq(found, path == WORLD, path.get_file())
		map.free()


func test_village_has_shop_and_cottage_doors_both_ways() -> void:
	for room: String in [SHOP, COTTAGE]:
		var door := _exit_to(VILLAGE, room)
		assert_false(door.is_empty(), "%s: drzwi z wioski" % room.get_file())
		assert_false(door["locked"], "%s: drzwi otwarte" % room.get_file())
		assert_false(_exit_to(room, VILLAGE).is_empty(), "%s: drzwi z powrotem na ulicę" % room.get_file())


func test_village_exit_cells_match_door_cells() -> void:
	# Drzwi wnętrza wyprowadzają na kratkę tuż pod drzwiami budynku.
	for room: String in [SHOP, COTTAGE]:
		var door := _exit_to(VILLAGE, room)
		var back := _exit_to(room, VILLAGE)
		assert_eq(back["spawn"], door["cell"] + Vector2i.DOWN, "%s: wyjście pod drzwi budynku" % room.get_file())


func test_villagers_and_signpost_have_talks() -> void:
	var talkers := 0
	for path: String in [VILLAGE, SHOP, COTTAGE]:
		var map := (load(path) as PackedScene).instantiate()
		for child in map.get_children():
			if child is Interactable:
				talkers += 1
				assert_true(child.talk != null and not child.talk.rules.is_empty(), "%s/%s: rozmowa" % [path.get_file(), child.name])
		map.free()
	assert_eq(talkers, 7, "drogowskaz, tablica ogłoszeń, 3 mieszkańców na zewnątrz, sklepikarz i mieszkanka we wnętrzach")


## Dane pierwszego przejścia z `map_path` do `target` (pusty słownik, gdy go nie ma); mapa nie zostaje w pamięci.
func _exit_to(map_path: String, target: String) -> Dictionary:
	var map := (load(map_path) as PackedScene).instantiate()
	var found := {}
	for child in map.get_children():
		if child is MapExit and child.target_map == target:
			found = {
				"flag": child.open_flag,
				"has_dialogue": child.locked_dialogue != null,
				"locked": MapExit.is_closed(target, child.open_flag, child.locked_dialogue != null, func(_f: String) -> bool: return false),
				"spawn": child.spawn_cell,
				"cell": Grid.to_cell(child.position),
			}
			break
	map.free()
	return found
