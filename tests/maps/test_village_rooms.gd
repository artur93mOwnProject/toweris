extends TestCase
## Każdy dom w Erabarze i Kohaku ma otwarte drzwi (projektant, 2026-12-27: zamknięte wyglądają jak błąd),
## a w środku coś do obejrzenia, do czego da się podejść. Skrzynie dają nagrodę tylko raz.

const VILLAGES: Array[String] = [VillageRooms.VILLAGE_MAP, VillageRooms.KOHAKU_MAP]
const BUILDINGS: Array[String] = ["house_", "inn_house", "shop", "windmill"]  ## początki nazw scen budynków z drzwiami


func test_every_building_has_a_way_in() -> void:
	for village in VILLAGES:
		var map := (load(village) as PackedScene).instantiate()
		var doors := {}
		for child in map.get_children():
			if child is MapExit and not child.is_locked():
				doors[Grid.to_cell(child.position)] = child
		for child in map.get_children():
			if child is MapObject and BUILDINGS.any(func(b: String) -> bool: return child.scene_file_path.get_file().begins_with(b)):
				var cell := Grid.to_cell(child.position)
				assert_true(doors.has(cell) and child.openings.has(Vector2i.ZERO), "%s: %s bez wejścia" % [village.get_file(), child.name])
		map.free()


func test_rooms_lead_back_to_their_own_door() -> void:
	for room: Dictionary in VillageRooms.ROOMS:
		var map := (load(room["scene"]) as PackedScene).instantiate()
		var exits := map.get_children().filter(func(n: Node) -> bool: return n is MapExit)
		assert_eq(exits.size(), 1, "%s: jedno wyjście" % room["name"])
		assert_eq([exits[0].target_map, exits[0].spawn_cell], [room["map"], room["street"]], room["name"])
		map.free()


func test_something_to_look_at_and_reach_in_every_room() -> void:
	for room: Dictionary in VillageRooms.ROOMS:
		var map := (load(room["scene"]) as PackedScene).instantiate()
		var collision := MapCollision.new(map)
		var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
		var things := map.get_children().filter(func(n: Node) -> bool: return n is Interactable)
		assert_true(things.size() > 0, "%s: pusto" % room["name"])
		for thing: Interactable in things:
			assert_true(thing.talk != null, "%s/%s bez rozmowy" % [room["name"], thing.name])
			thing.cell = Grid.to_cell(thing.position)
			var spots := thing.covered_cells()
			for offset in thing.reach_cells:
				spots.append(thing.cell + offset)
			assert_true(spots.any(func(c: Vector2i) -> bool: return StrollPlan.DIRECTIONS.any(func(d: Vector2i) -> bool: return reach.has(c + d))),
					"%s/%s: nie da się podejść" % [room["name"], thing.name])
		map.free()


func test_gifts_are_given_once() -> void:
	for gift: String in ["mill_note", "lodge_chest", "scholar_chest", "grandma_chest"]:
		var talk: Talk = load("res://data/talks/room_%s.tres" % gift)
		assert_true(talk.rules[0].gives_item != null or talk.rules[0].gives_gold > 0, gift)
		assert_true(talk.rules[0].missing_flags.has(talk.rules[0].sets_flag), "%s: tylko raz" % gift)
		assert_true(talk.rules[1].gives_item == null and talk.rules[1].gives_gold == 0, "%s: potem pusto" % gift)
