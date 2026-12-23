extends SceneTree
## Buduje mapę świata Nemoto (scenes/world/world.tscn): ląd otoczony morzem, w środku pień Hanataki znikający
## w chmurach, a od niego korzenie, które dzielą ląd na krainy. Gotowa do gry jest kraina 1 (południowy
## zachód): Erabara, rzeka spod korzenia, las, klify i tunel pod korzeniem do Kohaku w krainie stolicy (otwiera go paczka od starca).
## Kroki mogą zacząć losową walkę (data/encounters/region_1.tres).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_world.gd [-- --force]

const SCENE_PATH := "res://scenes/world/world.tscn"
const SIZE := Vector2i(160, 120)
const SEED := 21
const ENCOUNTERS := "res://data/encounters/region_1.tres"
const ICONS := "res://scenes/world/objects/world/"
const VILLAGE_MAP := "res://scenes/world/village.tscn"
const VILLAGE_ARRIVAL := Vector2i(37, 1)  # północny brzeg wioski (build_village.gd wypisuje tę kratkę)
const LOCKED_ROAD := "res://data/dialogues/locked_road.tres"
const KOHAKU_MAP := "res://scenes/world/kohaku.tscn"
const KOHAKU_ARRIVAL := Vector2i(8, 14)  # pod tunelem w miasteczku (build_kohaku.gd wypisuje tę kratkę)
const BRIDGE_SCENE := "res://scenes/world/objects/village/bridge.tscn"

const HANATAKA := Vector2i(80, 60)
const VILLAGE_DOOR := Vector2i(40, 82)
const START := VILLAGE_DOOR + Vector2i.DOWN
const HERO_OFFSET := Vector2(0, -4)  ## stopy małego bohatera (płótno 24–28 px)
const HERO_SHADOW := Vector2i(12, 4)

const LAND_RADIUS := Vector2(69, 50)
const COAST_WAVES := 0.16
## Korzenie od pnia do morza (czubki giną w wodzie): [punkty].
const ROOT_WIDTH := Vector2(9, 3.5)  ## przy pniu i na końcu
const ROOTS := [
	[Vector2i(77, 58), Vector2i(62, 64), Vector2i(46, 60), Vector2i(28, 65), Vector2i(12, 59), Vector2i(3, 62)],
	[Vector2i(83, 58), Vector2i(91, 72), Vector2i(102, 81), Vector2i(101, 97), Vector2i(110, 110), Vector2i(109, 116)],
	[Vector2i(78, 57), Vector2i(66, 46), Vector2i(62, 32), Vector2i(48, 22), Vector2i(43, 12), Vector2i(36, 7)],
	[Vector2i(82, 57), Vector2i(94, 46), Vector2i(97, 30), Vector2i(110, 18), Vector2i(116, 6)],
	[Vector2i(84, 60), Vector2i(102, 64), Vector2i(120, 56), Vector2i(140, 62), Vector2i(156, 57)],
]
## Boczne odnogi korzeni wchodzące w głąb krain: [punkty].
const BRANCH_WIDTH := Vector2(5, 2.5)
const BRANCHES := [
	[Vector2i(47, 61), Vector2i(43, 67), Vector2i(47, 74)],
	[Vector2i(101, 92), Vector2i(94, 95), Vector2i(86, 92)],
	[Vector2i(64, 40), Vector2i(54, 38), Vector2i(48, 31)],
	[Vector2i(28, 63), Vector2i(26, 56), Vector2i(31, 51)],
	[Vector2i(120, 57), Vector2i(127, 66), Vector2i(123, 73)],
	[Vector2i(96, 36), Vector2i(105, 37), Vector2i(109, 32)],
]
## Rzeka: wypływa spod zachodniego korzenia, mija Erabarę i wpada do morza.
const RIVER: Array[Vector2i] = [Vector2i(56, 69), Vector2i(54, 76), Vector2i(58, 84), Vector2i(53, 93),
		Vector2i(58, 102), Vector2i(56, 119)]
const RIVER_WIDTH := 2.0
const SPRING := Vector2i(56, 67)
const BRIDGE_ROW := 85  ## górny rząd mostu (2 kratki)
const PASSAGE_X := 94  ## kolumna przejścia pod korzeniem
const PASSAGE_ROWS := Vector2i(70, 87)
const PATH_WIDTH := 2.0
## Kępy terenu: [środek, półosie]
const FORESTS := [
	[Vector2(24, 76), Vector2(9, 5)], [Vector2(30, 92), Vector2(8, 6)], [Vector2(46, 96), Vector2(4, 6)],
	[Vector2(70, 96), Vector2(9, 5)], [Vector2(72, 75), Vector2(6, 4)], [Vector2(88, 98), Vector2(7, 6)],
	[Vector2(24, 48), Vector2(10, 6)], [Vector2(44, 44), Vector2(8, 7)], [Vector2(128, 78), Vector2(10, 6)],
	[Vector2(122, 98), Vector2(8, 5)],
]
const CLIFFS := [
	[Vector2(37, 72), Vector2(5, 2.6)], [Vector2(66, 86), Vector2(4, 2.6)], [Vector2(80, 88), Vector2(5, 3)], [Vector2(20, 84), Vector2(3, 2.4)],
	[Vector2(116, 40), Vector2(8, 5)], [Vector2(134, 46), Vector2(6, 5)], [Vector2(74, 24), Vector2(6, 3)],
	[Vector2(144, 84), Vector2(5, 3)],
]
const LAKES := [[Vector2(30, 34), Vector2(6, 4)], [Vector2(54, 52), Vector2(4, 3)], [Vector2(16, 40), Vector2(4, 3)],
		[Vector2(42, 53), Vector2(3, 2)], [Vector2(38, 36), Vector2(3, 3)], [Vector2(134, 90), Vector2(5, 3)]]
const SNOW := [[Vector2(80, 22), Vector2(26, 28)]]
const WASTE := [[Vector2(132, 38), Vector2(34, 26)]]
const LOOSE_TREES := [Rect2i(10, 64, 96, 46), 5, 0.3]  ## obszar, siatka, szansa
const LOOSE_CRAGS := [Rect2i(100, 14, 52, 42), 7, 0.5]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := WorldMapBuilder.new("World", SIZE, SEED)
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = 0.07
	_add_roots(map)
	_add_sea(map, noise)
	var passage := _passage(map)
	_add_paths(map, passage)
	map.add_terrain("cliff", map.blobs(CLIFFS, noise))
	map.add_terrain("forest", map.blobs(FORESTS, noise))
	map.add_terrain("snow", map.blobs(SNOW, noise))
	map.add_terrain("waste", map.blobs(WASTE, noise))
	map.paint_ground()
	var bridge := _add_bridge(map)
	map.open_cell(passage)
	map.add_object(ICONS + "hanataka.tscn", HANATAKA)
	map.add_object(ICONS + "village.tscn", VILLAGE_DOOR)
	map.add_object(ICONS + "root_gate.tscn", passage)
	map.add_object(ICONS + "spring.tscn", SPRING)
	map.reserve(Rect2i(VILLAGE_DOOR + Vector2i(-3, -4), Vector2i(7, 7)))
	map.scatter_icons("forest", LOOSE_TREES[0], LOOSE_TREES[1], LOOSE_TREES[2])
	map.scatter_icons("crags", LOOSE_CRAGS[0], LOOSE_CRAGS[1], LOOSE_CRAGS[2])
	map.add_exit("ExitVillage", Rect2i(VILLAGE_DOOR, Vector2i.ONE), VILLAGE_MAP, VILLAGE_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitPassage", Rect2i(passage, Vector2i.ONE), KOHAKU_MAP, KOHAKU_ARRIVAL, Vector2i.DOWN,
			LOCKED_ROAD, "quest_parcel")
	map.report_leaks(START, [] as Array[Rect2i])
	print("Przybycie z wioski: ", START, "; przejście pod korzeniem: ", passage, "; most: ", bridge)
	map.add_encounters(ENCOUNTERS)
	map.add_ambience()
	map.add_mini_hero(START, HERO_OFFSET, HERO_SHADOW)
	map.add_world_hud(HANATAKA)
	map.save(SCENE_PATH)
	quit()


func _add_roots(map: WorldMapBuilder) -> void:
	var roots := {}
	for points: Array in ROOTS:
		roots.merge(PathShape.cells_tapered(_typed(points), ROOT_WIDTH.x, ROOT_WIDTH.y))
	for points: Array in BRANCHES:
		roots.merge(PathShape.cells_tapered(_typed(points), BRANCH_WIDTH.x, BRANCH_WIDTH.y))
	map.add_terrain("root", _inside(roots, map.vertices()))


## Morze wokół lądu razem z rzeką i jeziorami: ten sam teren, więc ujście rzeki łączy się bez szwu.
func _add_sea(map: WorldMapBuilder, noise: FastNoiseLite) -> void:
	var land := TerrainShape.blob(Vector2(HANATAKA), LAND_RADIUS, noise, COAST_WAVES, map.vertices())
	TerrainShape.drop_specks(land, WorldMapBuilder.MIN_PATCH)
	var sea := TerrainShape.inverted(land, map.vertices())
	TerrainShape.drop_specks(sea, WorldMapBuilder.MIN_PATCH)
	sea.merge(_inside(PathShape.cells_along(RIVER, RIVER_WIDTH), map.vertices()))
	sea.merge(map.blobs(LAKES, noise))
	map.add_terrain("sea", sea)


## Kratka przejścia: najniższy rząd ściany korzenia w kolumnie PASSAGE_X.
func _passage(map: WorldMapBuilder) -> Vector2i:
	return Vector2i(PASSAGE_X, map.root_foot(PASSAGE_X, PASSAGE_ROWS))


func _add_paths(map: WorldMapBuilder, passage: Vector2i) -> void:
	var door := VILLAGE_DOOR
	var bridge := Vector2i(RIVER[2].x, BRIDGE_ROW + 1)
	map.add_walkway(Rect2i(door + Vector2i.DOWN, Vector2i(2, 4)))
	map.add_path([door + Vector2i(1, 4), Vector2i(48, 87), bridge, Vector2i(70, 90), Vector2i(82, 82), passage + Vector2i(1, 4),
			passage + Vector2i(1, 2)] as Array[Vector2i], PATH_WIDTH)
	map.settle_paths()


## Most tam, gdzie droga spotyka rzekę: ciągły odcinek wody w rzędach mostu, od środka rzeki na boki.
func _add_bridge(map: WorldMapBuilder) -> Rect2i:
	var left := RIVER[2].x
	var right := RIVER[2].x
	while _is_bridge_water(map, left - 1):
		left -= 1
	while _is_bridge_water(map, right + 1):
		right += 1
	var area := Rect2i(left, BRIDGE_ROW, right - left + 1, 2)
	map.carve_bridge(area)
	map.add_bridge_sprite(BRIDGE_SCENE, area)
	return area


func _is_bridge_water(map: WorldMapBuilder, x: int) -> bool:
	return [BRIDGE_ROW, BRIDGE_ROW + 1].any(func(y: int) -> bool:
		return map.obstacles.get_cell_source_id(Vector2i(x, y)) != -1)


func _typed(points: Array) -> Array[Vector2i]:
	var typed: Array[Vector2i] = []
	typed.assign(points)
	return typed


func _inside(cells: Dictionary, bounds: Rect2i) -> Dictionary:
	var result := {}
	for v: Vector2i in cells:
		if bounds.has_point(v):
			result[v] = true
	return result
