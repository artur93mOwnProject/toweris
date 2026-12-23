extends TestCase
## Mapa domu bohatera (pierwszy ekran gry): przejścia, ich blokady i kratki przybycia są wpisane także w sąsiednich
## mapach i w prologu, więc przebudowa terenu nie może ich ruszyć.

const HOME := "res://scenes/world/home.tscn"
const WORLD := "res://scenes/world/"
const DOOR := Vector2i(17, 12)
const AXE_LOG := Vector2i(22, 14)
## nazwa -> [kratki, mapa docelowa, kratka przybycia tam, flaga, dialog blokady]
const EXITS := {
	"ExitForest": [Rect2i(24, 0, 4, 1), "forest_1.tscn", Vector2i(21, 24), "quest_firewood", "locked_see_mom.tres"],
	"ExitRocks": [Rect2i(0, 8, 1, 4), "rocks.tscn", Vector2i(34, 14), "prologue_done", "locked_chores.tres"],
	"ExitVillage": [Rect2i(35, 15, 1, 4), "village.tscn", Vector2i(1, 27), "prologue_done", "locked_chores.tres"],
	"ExitDoor": [Rect2i(17, 12, 1, 1), "house_ground.tscn", Vector2i(7, 14), "", ""],
}

var _map: Node
var _collision: MapCollision
var _reach: Dictionary


func test_exits_stay_where_other_maps_expect_them() -> void:
	_open()
	for exit_name: String in EXITS:
		var expected: Array = EXITS[exit_name]
		var exit: MapExit = _map.get_node(exit_name)
		assert_eq(Rect2i(exit.cell + exit.area.position, exit.area.size), expected[0], exit_name)
		assert_eq(exit.target_map.get_file(), expected[1], exit_name)
		assert_eq(exit.spawn_cell, expected[2], exit_name)
		assert_eq(exit.open_flag, expected[3], exit_name)
		assert_eq(exit.locked_dialogue.resource_path.get_file() if exit.locked_dialogue else "", expected[4], exit_name)
	_map.free()


func test_arrivals_from_neighbours_are_reachable() -> void:
	_open()
	for exit_name: String in EXITS:
		var neighbour := (load(WORLD + EXITS[exit_name][1]) as PackedScene).instantiate()
		var arrivals := 0
		for child in neighbour.get_children():
			if child is MapExit and child.target_map == HOME:
				arrivals += 1
				assert_true(_collision.is_walkable(child.spawn_cell) and _reach.has(child.spawn_cell),
						"przybycie z %s na %s" % [EXITS[exit_name][1], child.spawn_cell])
		assert_true(arrivals > 0, "%s prowadzi do domu" % EXITS[exit_name][1])
		neighbour.free()
	_map.free()


func test_prologue_objects_are_reachable() -> void:
	_open()
	assert_eq(Grid.to_cell((_map.get_node("HeroHouse") as Node2D).position), DOOR)
	assert_eq(Grid.to_cell((_map.get_node("ChoppingLog") as Node2D).position), AXE_LOG)
	for side in MapReach.DIRECTIONS:
		assert_true(_reach.has(AXE_LOG + side) or side == Vector2i.UP, "dojście do siekiery od strony %s" % side)
	_map.free()


func test_hero_can_walk_around_the_house() -> void:
	_open()
	for cell: Vector2i in [Vector2i(13, 9), Vector2i(17, 5), Vector2i(21, 9)]:
		assert_true(_reach.has(cell), "obejście domu: %s" % cell)
	_map.free()


func test_first_view_has_hills_water_and_light() -> void:
	_open()
	var obstacles: TileMapLayer = _map.get_node("Obstacles")
	var first_view := Rect2i(3, 5, 29, 16)  # kratki widoczne, gdy bohater stoi przed drzwiami
	var hills := obstacles.get_used_cells_by_id(HillMapBuilder.HILL_SOURCE)
	assert_true(hills.any(func(c: Vector2i) -> bool: return first_view.has_point(c)), "góry widać w pierwszym kadrze")
	assert_true(_map.get_node_or_null("LivingWater") is LivingWater, "oczko ma żywą wodę")
	assert_true(_map.get_node("OutdoorAmbience").get("sun_shafts"), "smugi słońca włączone")
	_map.free()


func test_house_does_not_stand_on_terrain() -> void:
	_open()
	var obstacles: TileMapLayer = _map.get_node("Obstacles")
	for cell in (_map.get_node("HeroHouse") as MapObject).covered_cells():
		assert_eq(obstacles.get_cell_source_id(cell), -1, "pod domem nie ma góry ani wody: %s" % cell)
	_map.free()


func test_hills_leave_kept_clear_cells() -> void:
	var clear := Rect2i(8, 6, 6, 5)
	var builder := HillMapBuilder.new("Probe", Vector2i(24, 18), 1)
	builder.keep_clear(clear)
	var everywhere := {}
	for y in range(-4, 23):
		for x in range(-4, 29):
			everywhere[Vector2i(x, y)] = true
	builder.add_hills([everywhere] as Array[Dictionary])
	builder.paint_ground()
	assert_true(builder.obstacles.get_used_cells().size() > 0, "góry powstały")
	for y in range(clear.position.y, clear.end.y):
		for x in range(clear.position.x, clear.end.x):
			assert_true(builder.is_free(Vector2i(x, y)), "wolna kratka %s" % Vector2i(x, y))
	builder.root.free()


func test_south_edge_trees_have_uneven_gaps_and_skip_paths() -> void:
	var builder := HillMapBuilder.new("Probe", Vector2i(40, 12), 3)
	builder.add_path([Vector2i(20, 2), Vector2i(20, 14)] as Array[Vector2i], 3.0)
	builder.plant_south_edge()
	var columns: Array[int] = []
	for child in builder.root.get_children():
		if child is MapObject:
			assert_eq(child.cell.y, builder.size.y - 1, "drzewo w ostatnim rzędzie")
			columns.append(child.cell.x)
	assert_true(columns.size() > 5, "drzewa rosną po obu stronach drogi")
	var gaps := {}
	for i in range(1, columns.size()):
		var gap := columns[i] - columns[i - 1]
		gaps[gap] = true
		assert_true(gap >= TerrainMapBuilder.EDGE_GAP.x, "korony się nie nakładają: odstęp %d" % gap)
	assert_true(gaps.has(TerrainMapBuilder.EDGE_GAP.x) and gaps.has(TerrainMapBuilder.EDGE_GAP.y), "odstępy są różne")
	var exit := builder.edge_area(Vector2i.DOWN)
	assert_false(exit.size == Vector2i.ZERO, "droga wychodzi na południe")
	for x in range(exit.position.x, exit.end.x):
		assert_false(builder._solid.has(Vector2i(x, exit.position.y)), "droga wolna: %d" % x)
	builder.root.free()


func _open() -> void:
	_map = (load(HOME) as PackedScene).instantiate()
	_collision = MapCollision.new(_map)
	_reach = MapReach.reachable(_collision.hero_cell, _collision.bounds, _collision.is_walkable)
