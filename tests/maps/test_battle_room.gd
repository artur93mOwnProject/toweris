extends TestCase
## Zasada projektanta: walka nigdy nie dzieje się na ścianie. Na każdej mapie z potworami, wszędzie, gdzie może
## dojść do spotkania, wszyscy walczący stoją na kratkach, do których bohater dochodzi.

const MAPS_DIR := "res://scenes/world/"
const VIEW := Vector2(480, 270)
const SAMPLES := 60  ## tyle miejsc spotkania na mapę, równo rozłożonych
const MAX_CROWD := 3
const PARTY_SIZES: Array[int] = [1, 2]  ## sam bohater i z Asebim


func test_fights_stay_on_walkable_ground_on_every_map() -> void:
	var checked := 0
	for file in DirAccess.get_files_at(MAPS_DIR):
		if not file.ends_with(".tscn"):
			continue
		var map := (load(MAPS_DIR + file) as PackedScene).instantiate()
		if map.get_children().any(func(n: Node) -> bool: return n is Monster or n is RandomEncounters):
			_check_map(file, map)
			checked += 1
		map.free()
	assert_true(checked >= 3, "mapy z potworami: %d" % checked)


func _check_map(file: String, map: Node) -> void:
	var collision := MapCollision.new(map)
	var floor_cells := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
	var walkable := func(c: Vector2i) -> bool: return floor_cells.has(c)
	var rect := Rect2(collision.bounds.position * Grid.TILE_SIZE, collision.bounds.size * Grid.TILE_SIZE)
	var cells := floor_cells.keys()
	cells.sort()
	for i in SAMPLES:
		var hero: Vector2i = cells[i * cells.size() / SAMPLES]
		for side in MapReach.DIRECTIONS:
			if not floor_cells.has(hero + side):
				continue
			var crowd := 1 + i % MAX_CROWD
			for party in PARTY_SIZES:
				var arena := BattleArena.layout(Grid.to_position(hero), Grid.to_position(hero + side), rect, VIEW, walkable, party, crowd)
				for spot in arena.hero_spots + arena.monster_spots:
					assert_true(floor_cells.has(Grid.to_cell(spot)), "%s: spotkanie %s, ktoś stoi w ścianie %s" % [file, hero, Grid.to_cell(spot)])
			break
