extends TestCase
## Układ wioski: wyjścia, kratki przybycia, budynki, mostek i mieszkańcy są wpisani także w sąsiednich mapach
## i wnętrzach, więc przebudowa terenu nie może ich ruszyć. Połączenia i rozmowy sprawdza test_village.gd.

const VILLAGE := "res://scenes/world/village.tscn"
const WORLD := "res://scenes/world/"
## nazwa -> [kratki, mapa docelowa, kratka przybycia tam, kratka przybycia stamtąd]
const EXITS := {
	"ExitHome": [Rect2i(0, 25, 1, 4), "home.tscn", Vector2i(34, 16), Vector2i(1, 27)],
	"ExitPond": [Rect2i(63, 15, 1, 4), "pond.tscn", Vector2i(1, 11), Vector2i(62, 17)],
	"ExitWorld": [Rect2i(35, 0, 4, 1), "world.tscn", Vector2i(40, 83), Vector2i(37, 1)],
	"ExitCottage": [Rect2i(19, 21, 1, 1), "cottage.tscn", Vector2i(7, 14), Vector2i(19, 22)],
	"ExitShop": [Rect2i(44, 16, 1, 1), "shop.tscn", Vector2i(7, 14), Vector2i(44, 17)],
}
## Budynki i ich drzwi (kratka obiektu = kratka drzwi).
const DOORS := {
	"windmill": Vector2i(6, 16), "house_red": Vector2i(19, 21), "house_ochre": Vector2i(28, 16),
	"shop": Vector2i(44, 16), "house_stone": Vector2i(54, 13), "house_wood": Vector2i(27, 35),
}
## Rzeczy i mieszkańcy, do których się podchodzi.
const PLACES := [
	["well", Vector2i(34, 25)], ["market_stall", Vector2i(28, 22)], ["market_stall", Vector2i(40, 22)],
	["signpost", Vector2i(14, 29)], ["notice_board", Vector2i(24, 22)], ["swing_oak", Vector2i(49, 26)],
	["bench", Vector2i(46, 28)], ["bench", Vector2i(52, 29)],
	["man", Vector2i(31, 25)], ["child", Vector2i(51, 27)], ["hunter", Vector2i(32, 35)],
]
const BRIDGE := Rect2i(10, 26, 3, 2)

var _map: Node
var _collision: MapCollision
var _reach: Dictionary


func before_each() -> void:
	_map = (load(VILLAGE) as PackedScene).instantiate()
	_collision = MapCollision.new(_map)
	_reach = MapReach.reachable(_collision.hero_cell, _collision.bounds, _collision.is_walkable)


func after_each() -> void:
	_map.free()


func test_exits_and_arrivals_stay_in_place() -> void:
	for exit_name: String in EXITS:
		var expected: Array = EXITS[exit_name]
		var exit: MapExit = _map.get_node(exit_name)
		assert_eq(Rect2i(exit.cell + exit.area.position, exit.area.size), expected[0], exit_name)
		assert_eq(exit.target_map.get_file(), expected[1], exit_name)
		assert_eq(exit.spawn_cell, expected[2], exit_name)
		assert_true(_reach.has(expected[3]), "%s: kratka przybycia %s wolna i osiągalna" % [exit_name, expected[3]])
		var neighbour := (load(WORLD + expected[1]) as PackedScene).instantiate()
		var back := neighbour.get_children().filter(func(n: Node) -> bool: return n is MapExit and n.target_map == VILLAGE)
		assert_eq(back.map(func(e: MapExit) -> Vector2i: return e.spawn_cell), [expected[3]], "%s: powrót" % exit_name)
		neighbour.free()


func test_buildings_stay_in_place_with_a_way_to_every_door() -> void:
	for building: String in DOORS:
		assert_true(_has_object(building, DOORS[building]), "%s na %s" % [building, DOORS[building]])
		assert_true(_reach.has(DOORS[building] + Vector2i.DOWN), "dojście do drzwi: %s" % building)


func test_places_and_villagers_stay_in_place_and_are_reachable() -> void:
	for place: Array in PLACES:
		assert_true(_has_object(place[0], place[1]), "%s na %s" % place)
		var near: Array[Vector2i] = []
		for object in _objects():
			if Grid.to_cell(object.position) == place[1]:
				near.assign(object.covered_cells())
		assert_true(near.any(func(c: Vector2i) -> bool:
				return MapReach.DIRECTIONS.any(func(d: Vector2i) -> bool: return _reach.has(c + d))), "dojście: %s %s" % place)


func test_bridge_is_the_only_way_over_the_stream() -> void:
	for y in range(BRIDGE.position.y, BRIDGE.end.y):
		for x in range(BRIDGE.position.x, BRIDGE.end.x):
			assert_true(_reach.has(Vector2i(x, y)), "mostek %s" % Vector2i(x, y))
	var no_bridge := func(c: Vector2i) -> bool: return not BRIDGE.has_point(c) and _collision.is_walkable(c)
	var west := MapReach.reachable(EXITS["ExitHome"][3], _collision.bounds, no_bridge)
	assert_true(west.has(DOORS["windmill"] + Vector2i.DOWN), "młyn stoi na zachodnim brzegu")
	assert_false(west.has(EXITS["ExitPond"][3]), "bez mostka strumień dzieli wieś")


func test_objects_do_not_stand_on_water_or_hills() -> void:
	var obstacles: TileMapLayer = _map.get_node("Obstacles")
	for name: String in DOORS:
		_assert_dry(name, DOORS[name], obstacles)
	for place: Array in PLACES:
		_assert_dry(place[0], place[1], obstacles)


func test_tree_crowns_do_not_hide_doors_exits_and_villagers() -> void:
	var cells: Array[Vector2i] = []
	for exit_name: String in EXITS:
		cells.append(EXITS[exit_name][3])
		var area: Rect2i = EXITS[exit_name][0]
		for y in range(area.position.y, area.end.y):
			for x in range(area.position.x, area.end.x):
				cells.append(Vector2i(x, y))
	for building: String in DOORS:
		cells.append_array([DOORS[building], DOORS[building] + Vector2i.DOWN])
	for place: Array in PLACES:
		cells.append(place[1])
	for tree in _objects().filter(TreeCrown.is_tree):
		for cell in cells:
			assert_false(TreeCrown.hides(tree, cell), "%s zasłania kratkę %s" % [tree.name, cell])


func test_village_has_hills_living_water_and_light() -> void:
	var obstacles: TileMapLayer = _map.get_node("Obstacles")
	assert_true(obstacles.get_used_cells_by_id(HillMapBuilder.HILL_SOURCE).size() > 0, "góry w rogach")
	assert_true(_map.get_node_or_null("LivingWater") is LivingWater, "żywa woda")
	assert_true(_map.get_node("OutdoorAmbience").get("sun_shafts"), "smugi słońca włączone")


func _assert_dry(name: String, cell: Vector2i, obstacles: TileMapLayer) -> void:
	for object in _objects():
		if Grid.to_cell(object.position) == cell:
			for c in object.covered_cells():
				assert_eq(obstacles.get_cell_source_id(c), -1, "pod %s na %s nie ma wody ani góry" % [name, c])


func _has_object(scene_name: String, cell: Vector2i) -> bool:
	return _objects().any(func(o: MapObject) -> bool:
			return o.scene_file_path.get_file().get_basename() == scene_name and Grid.to_cell(o.position) == cell)


func _objects() -> Array[MapObject]:
	var result: Array[MapObject] = []
	for child in _map.get_children():
		if child is MapObject:
			result.append(child)
	return result


func test_builder_stream_crosses_roads_but_hills_and_crowns_keep_away() -> void:
	var builder := HillMapBuilder.new("Probe", Vector2i(24, 18), 4)
	builder.add_path([Vector2i(-2, 12), Vector2i(26, 12)] as Array[Vector2i], 3.0)
	builder.settle_paths()
	builder.add_stream(func(_y: int) -> int: return 11, func(y: int) -> int: return 2 if y > 6 else 3)
	var everywhere := {}
	for y in range(-4, 23):
		for x in range(-4, 29):
			everywhere[Vector2i(x, y)] = true
	builder.add_hills([everywhere] as Array[Dictionary])
	builder.paint_ground()
	for y in 18:
		assert_eq(builder.obstacles.get_cell_source_id(Vector2i(11, y)), VillageMapBuilder.WATER_SOURCE, "woda w rzędzie %d" % y)
	builder.root.free()
	var meadow := HillMapBuilder.new("Probe", Vector2i(24, 18), 4)
	meadow.keep_in_view([Vector2i(10, 8)] as Array[Vector2i])
	assert_false(meadow.place_nature("tree_oak", Vector2i(10, 11)), "korona zasłoniłaby kratkę")
	assert_true(meadow.place_nature("tree_oak", Vector2i(10, 6)), "drzewo za kratką może stać")
	assert_true(meadow.place_nature("bush_round", Vector2i(10, 9)), "krzak nie zasłania")
	meadow.root.free()
