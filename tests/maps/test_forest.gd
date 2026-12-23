extends TestCase
## Mapa lasu prologu: wyjście, kłody, strażnicy i potwory mają stałe kratki (dom, prolog i start `--boss` na nich
## polegają), więc przebudowa terenu nie może ich ruszyć. Fabułę lasu sprawdza tests/world/test_forest_prologue.gd.

const FOREST := "res://scenes/world/forest_1.tscn"
const HOME := "res://scenes/world/home.tscn"
const BOSS_START := "res://data/dev_starts/boss.tres"
const ARRIVAL := Vector2i(21, 24)
const HOME_ARRIVAL := Vector2i(26, 1)
const EXIT_AREA := Rect2i(19, 25, 4, 1)
const LOG_CELLS: Array[Vector2i] = [Vector2i(7, 9), Vector2i(29, 7), Vector2i(9, 19)]
const GUARD_CELLS: Array[Vector2i] = [Vector2i(8, 9), Vector2i(28, 7), Vector2i(9, 18)]
const WANDER_CELLS: Array[Vector2i] = [Vector2i(20, 16), Vector2i(31, 17)]
const KING_CELL := Vector2i(21, 20)
const WANDER_ROOM := 12  ## tyle wolnych kratek w zasięgu krążącego slime'a wystarcza, żeby naprawdę chodził

var _map: Node
var _collision: MapCollision
var _reach: Dictionary


func before_each() -> void:
	_map = (load(FOREST) as PackedScene).instantiate()
	_collision = MapCollision.new(_map)
	_reach = MapReach.reachable(_collision.hero_cell, _collision.bounds, _collision.is_walkable)


func after_each() -> void:
	_map.free()


func test_exit_and_arrival_stay_in_place() -> void:
	var exit: MapExit = _map.get_node("ExitHome")
	assert_eq(Rect2i(exit.cell + exit.area.position, exit.area.size), EXIT_AREA)
	assert_eq(exit.target_map, HOME)
	assert_eq(exit.spawn_cell, HOME_ARRIVAL)
	assert_eq(_collision.hero_cell, ARRIVAL)
	assert_true(_collision.is_walkable(ARRIVAL))
	var boss: DevStart = load(BOSS_START)
	assert_eq(boss.map, FOREST)
	assert_true(_reach.has(boss.spawn), "start --boss na wolnej kratce")


func test_logs_and_guards_stay_in_place_and_are_reachable() -> void:
	for i in LOG_CELLS.size():
		var log_node: Node2D = _map.get_node("FallenLog%d" % (i + 1))
		var guard: Monster = _map.get_node("SlimeGuard%d" % (i + 1))
		assert_eq(Grid.to_cell(log_node.position), LOG_CELLS[i], log_node.name)
		assert_eq(log_node.get("done_flag"), "forest_log_%d_chopped" % (i + 1))
		assert_eq(log_node.get("guard"), guard)
		assert_eq(Grid.to_cell(guard.position), GUARD_CELLS[i], guard.name)
		assert_eq(guard.defeat_flag, "forest_guard_%d_defeated" % (i + 1))
		assert_true(_reach.has(GUARD_CELLS[i]), "dojście do kłody i strażnika %d" % (i + 1))
		var sides := MapReach.DIRECTIONS.filter(func(d: Vector2i) -> bool: return _reach.has(GUARD_CELLS[i] + d))
		assert_true(sides.size() >= 2, "do strażnika %d da się podejść" % (i + 1))


func test_wandering_slimes_have_room() -> void:
	for i in WANDER_CELLS.size():
		var slime: Monster = _map.get_node("SlimeWander%d" % (i + 1))
		assert_eq(Grid.to_cell(slime.position), WANDER_CELLS[i], slime.name)
		assert_true(slime.wander)
		assert_true(_reach.has(WANDER_CELLS[i]), "dojście do %s" % slime.name)
		var room := _reach.keys().filter(func(c: Vector2i) -> bool: return (c - WANDER_CELLS[i]).length() <= slime.wander_radius)
		assert_true(room.size() >= WANDER_ROOM, "%s ma %d kratek" % [slime.name, room.size()])


func test_king_slime_ambush_has_room_at_every_exit_cell() -> void:
	var king: Monster = _map.get_node("KingSlime")
	assert_eq(Grid.to_cell(king.position), KING_CELL)
	var footprint := Grid.centered_footprint(king.footprint)
	assert_true(AmbushSpot._fits(KING_CELL, footprint, _collision.is_walkable), "zapasowe miejsce")
	for x in range(EXIT_AREA.position.x, EXIT_AREA.end.x):
		var from := Vector2i(x, EXIT_AREA.position.y)  # zasadzka rusza, gdy bohater stanie na kratce wyjścia
		if not _reach.has(from):
			continue
		var is_free := func(c: Vector2i) -> bool: return c != from and _reach.has(c)
		var back := AmbushSpot.retreat(from, Vector2i.DOWN, is_free)
		assert_eq(back, from + Vector2i.UP * AmbushSpot.RETREAT, "pełny odskok z %s" % from)
		var spot := AmbushSpot.landing(from, back, Vector2i.DOWN, footprint, is_free)
		assert_true(spot in [from + Vector2i.UP, from + Vector2i.UP * 2], "King Slime spada przed bohatera z %s: %s" % [from, spot])


func test_tree_crowns_do_not_hide_logs_and_monsters() -> void:
	var cells: Array[Vector2i] = []
	cells.append_array(LOG_CELLS + GUARD_CELLS + WANDER_CELLS)
	for cell in cells:
		var middle := (Vector2(cell) + Vector2.ONE / 2.0) * Grid.TILE_SIZE
		for tree in _trees():
			var sprite: Sprite2D = tree.get_node("Sprite")
			var crown := Rect2(tree.position + sprite.position + sprite.get_rect().position, sprite.get_rect().size)
			assert_false(Grid.to_cell(tree.position).y > cell.y and crown.has_point(middle),
					"%s zasłania kratkę %s" % [tree.name, cell])


func test_first_view_is_deep_forest_with_light() -> void:
	var inner_view := Rect2i(9, 10, 25, 12)  # kadr przy przybyciu bez pasa przy brzegach mapy
	var inside := _trees().filter(func(t: MapObject) -> bool: return inner_view.has_point(Grid.to_cell(t.position)))
	assert_true(inside.size() >= 6, "drzewa wchodzą między ścieżki: %d" % inside.size())
	assert_true(_map.get_node("OutdoorAmbience").get("sun_shafts"), "smugi słońca włączone")
	var obstacles: TileMapLayer = _map.get_node("Obstacles")
	assert_true(obstacles.get_used_cells_by_id(HillMapBuilder.HILL_SOURCE).size() > 0, "góry w rogach")


func test_thicket_is_denser_than_woods_and_stays_inside_its_cells() -> void:
	var cells := {}
	for y in range(3, 15):
		for x in range(3, 21):
			cells[Vector2i(x, y)] = true
	var counts: Array[int] = []
	for dense: bool in [false, true]:
		var builder := HillMapBuilder.new("Probe", Vector2i(24, 18), 5)
		if dense:
			builder.fill_thicket(cells)
		else:
			builder.fill_woods(cells)
		var trees := 0
		for child in builder.root.get_children():
			if child is MapObject:
				assert_true(cells.has(child.cell), "%s poza kępą" % child.name)
				trees += int(child.name.begins_with("Tree"))
		counts.append(trees)
		builder.root.free()
	assert_true(counts[1] > counts[0], "drzewa: las %d, gęstwina %d" % counts)


func _trees() -> Array[MapObject]:
	var trees: Array[MapObject] = []
	for child in _map.get_children():
		if child is MapObject and child.name.begins_with("Tree"):
			trees.append(child)
	return trees
