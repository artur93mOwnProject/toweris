extends SceneTree
## Buduje mapę świata Nemoto (scenes/world/world.tscn): ląd otoczony morzem, w środku pień Hanataki znikający
## w chmurach, a od niego korzenie, które dzielą ląd na krainy. Gotowa do gry jest kraina 1 (południowy
## zachód): Erabara, rzeka spod korzenia, las, klify i Kohaku u stóp wschodniego korzenia (otwiera je paczka od starca).
## Kroki mogą zacząć losową walkę (data/encounters/region_1.tres).
##
## Teren gracz widzi jako jeden obraz (WorldPainting), kafelki pod nim trzymają kolizje i krainy.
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
const KOHAKU_ARRIVAL := Vector2i(27, 36)  # południowy brzeg miasteczka (build_kohaku.gd wypisuje tę kratkę)
const BRIDGE_SCENE := "res://scenes/world/objects/world/bridge.tscn"  ## dłuższy niż w wiosce: sięga lewego brzegu

const HANATAKA := Vector2i(80, 60)
const VILLAGE_DOOR := Vector2i(40, 82)
const START := VILLAGE_DOOR + Vector2i.DOWN
const HERO_OFFSET := Vector2(0, -4)  ## stopy małego bohatera (płótno 24–28 px)
const HERO_SHADOW := Vector2i(12, 4)

const LAND_RADIUS := Vector2(69, 50)
const COAST_WAVES := 0.16
## Kraina 1 zachowuje dawny brzeg (te same przejścia); dalsze krainy mają łagodniejsze zatoki i półwyspy.
const HOME_COAST := Rect2i(0, 61, 110, 60)  ## wierzchołki
const FAR_RADIUS := Vector2(68, 46)
const FAR_WAVES := 0.2
const FAR_FREQUENCY := 0.028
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
const KOHAKU_DOOR := Vector2i(91, 85)  ## miasteczko u stóp korzenia (namalowane: PATCHES w paint_world.py)
const PATH_WIDTH := 2.0
## Kępy terenu: [środek, półosie]
const FORESTS := [
	[Vector2(24, 76), Vector2(9, 5)], [Vector2(30, 92), Vector2(8, 6)], [Vector2(46, 96), Vector2(4, 6)],
	[Vector2(70, 96), Vector2(9, 5)], [Vector2(72, 75), Vector2(6, 4)], [Vector2(88, 98), Vector2(7, 6)],
	[Vector2(24, 48), Vector2(10, 6)], [Vector2(44, 44), Vector2(8, 7)], [Vector2(128, 78), Vector2(10, 6)],
	[Vector2(122, 98), Vector2(8, 5)], [Vector2(62, 14), Vector2(5, 3)], [Vector2(92, 41), Vector2(3, 4)], [Vector2(28, 20), Vector2(5, 4)],
	[Vector2(142, 71), Vector2(6, 3)],
]
const CLIFFS := [
	[Vector2(37, 72), Vector2(5, 2.6)], [Vector2(66, 86), Vector2(4, 2.6)], [Vector2(80, 88), Vector2(5, 3)], [Vector2(20, 84), Vector2(3, 2.4)],
]  ## góry dalszych krain stawia malarz i sam zajmuje ich kratki (WorldPainting.CELLS)
const LAKES := [[Vector2(54, 52), Vector2(5, 3)], [Vector2(42, 53), Vector2(3, 2)], [Vector2(28, 33), Vector2(5, 3)],
		[Vector2(134, 98), Vector2(5, 3)], [Vector2(141, 52), Vector2(3, 2)]]
const SNOW := [[Vector2(80, 22), Vector2(26, 28)]]
const WASTE := [[Vector2(132, 38), Vector2(34, 26)]]
const LOOSE_TREES := [Rect2i(10, 64, 96, 46), 5, 0.3]  ## obszar, siatka, szansa
## Ciekawe miejsca krainy 1; do ruin i pod kwitnące drzewo da się wejść, reszta na razie tylko do oglądania. [ikona, kratka]
const SIGN_LIFT := 74  ## ile pikseli nad wejściem wisi nazwa
const RUINS_DOOR := Vector2i(62, 79)
const RUINS_MAP := "res://scenes/world/ruins.tscn"
const RUINS_ARRIVAL := Vector2i(32, 16)  # wschodni brzeg polany (build_ruins.gd wypisuje tę kratkę)
const BLOSSOM_DOOR := Vector2i(50, 78)
const BLOSSOM_MAP := "res://scenes/world/blossom.tscn"
const BLOSSOM_ARRIVAL := Vector2i(14, 20)  # południowy brzeg wzgórza (build_blossom.gd wypisuje tę kratkę)
const SIGHT_SIGN_LIFT := 40
const CLEARING := 4  ## wolny pas (wierzchołki) między korzeniem, górami i lasem, żeby się nie zlewały
## Kominy na obrazie terenu (piksele mapy): Erabara, Kohaku, stolica w dali.
const CHIMNEYS := [Vector2(613, 1262), Vector2(682, 1289), Vector2(1425, 1294), Vector2(1513, 1321), Vector2(1723, 1117)]
const SIGHTS := [
	["blossom_tree", BLOSSOM_DOOR], ["ruins", RUINS_DOOR],
	["hills", Vector2i(35, 78)], ["hills", Vector2i(47, 80)], ["hills", Vector2i(51, 72)], ["hills", Vector2i(62, 73)],
	["hills", Vector2i(84, 78)],
]
## Droga na obrazie (kratki, ułamki): łagodna krzywa od wioski przez most do Kohaku.
const PAINTED_ROAD := [Vector2(40.5, 83.2), Vector2(41.2, 85.5), Vector2(45, 87.3), Vector2(50, 87.2), Vector2(56, 86),
		Vector2(62, 87.3), Vector2(69.5, 89.6), Vector2(76, 86), Vector2(82, 82.6), Vector2(86.5, 84), Vector2(89.5, 87), Vector2(91.6, 87.2), Vector2(91.7, 85.8)]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := WorldMapBuilder.new("World", SIZE, SEED)
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = 0.07
	var roots := _add_roots(map)
	_add_sea(map, noise)
	_add_paths(map)
	var cliffs := map.blobs(CLIFFS, noise)
	var forests := map.blobs(FORESTS, noise)
	TerrainShape.keep_away(cliffs, roots, CLEARING)
	map.add_terrain("cliff", cliffs)
	TerrainShape.keep_away(forests, roots, CLEARING)
	TerrainShape.keep_away(forests, cliffs, CLEARING)
	TerrainShape.drop_specks(forests, WorldMapBuilder.MIN_PATCH)
	map.add_terrain("forest", forests)
	map.add_terrain("snow", map.blobs(SNOW, noise))
	map.add_terrain("waste", map.blobs(WASTE, noise))
	map.paint_ground()
	var bridge := _add_bridge(map)
	map.add_object(ICONS + "hanataka.tscn", HANATAKA)
	map.add_object(ICONS + "village_site.tscn", VILLAGE_DOOR)
	map.add_object(ICONS + "village_site.tscn", KOHAKU_DOOR)
	map.add_object(ICONS + "spring_site.tscn", SPRING)
	map.reserve(Rect2i(VILLAGE_DOOR + Vector2i(-3, -4), Vector2i(7, 7)))
	map.reserve(Rect2i(KOHAKU_DOOR + Vector2i(-3, -4), Vector2i(7, 7)))
	for sight: Array in SIGHTS:
		map.add_checked(ICONS + sight[0] + ".tscn", sight[1])
	map.scatter_icons("grove", LOOSE_TREES[0], LOOSE_TREES[1], LOOSE_TREES[2])
	map.add_exit("ExitVillage", Rect2i(VILLAGE_DOOR, Vector2i.ONE), VILLAGE_MAP, VILLAGE_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitKohaku", Rect2i(KOHAKU_DOOR, Vector2i.ONE), KOHAKU_MAP, KOHAKU_ARRIVAL, Vector2i.UP,
			LOCKED_ROAD, "quest_parcel")
	map.add_exit("ExitRuins", Rect2i(RUINS_DOOR, Vector2i.ONE), RUINS_MAP, RUINS_ARRIVAL, Vector2i.LEFT)
	map.add_exit("ExitBlossom", Rect2i(BLOSSOM_DOOR, Vector2i.ONE), BLOSSOM_MAP, BLOSSOM_ARRIVAL, Vector2i.UP)
	map.report_leaks(START, [] as Array[Rect2i])
	print("Przybycie z wioski: ", START, "; z Kohaku: ", KOHAKU_DOOR + Vector2i.DOWN, "; most: ", bridge)
	map.add_encounters(ENCOUNTERS)
	map.add_ambience()
	map.add_life(HANATAKA, CHIMNEYS)
	map.add_mini_hero(START, HERO_OFFSET, HERO_SHADOW)
	map.add_world_hud(HANATAKA)
	map.add_place_sign("MAP_VILLAGE", VILLAGE_DOOR, SIGN_LIFT)
	map.add_place_sign("MAP_KOHAKU", KOHAKU_DOOR, SIGN_LIFT)
	map.add_place_sign("MAP_RUINS", RUINS_DOOR, SIGHT_SIGN_LIFT)
	map.add_place_sign("MAP_BLOSSOM", BLOSSOM_DOOR, SIGHT_SIGN_LIFT)
	WorldPainting.dress(map, _root_curves(), PAINTED_ROAD)
	map.save(SCENE_PATH)
	quit()


## Osie korzeni dla malarza: [punkty, szerokość na początku, szerokość na końcu].
func _root_curves() -> Array:
	var curves: Array = ROOTS.map(func(points: Array) -> Array: return [points, ROOT_WIDTH.x, ROOT_WIDTH.y])
	curves.append_array(BRANCHES.map(func(points: Array) -> Array: return [points, BRANCH_WIDTH.x, BRANCH_WIDTH.y]))
	return curves


func _add_roots(map: WorldMapBuilder) -> Dictionary:
	var roots := {}
	for points: Array in ROOTS:
		roots.merge(PathShape.cells_tapered(_typed(points), ROOT_WIDTH.x, ROOT_WIDTH.y))
	for points: Array in BRANCHES:
		roots.merge(PathShape.cells_tapered(_typed(points), BRANCH_WIDTH.x, BRANCH_WIDTH.y))
	roots = _inside(roots, map.vertices())
	map.add_terrain("root", roots)
	return roots


## Morze wokół lądu razem z rzeką i jeziorami: ten sam teren, więc ujście rzeki łączy się bez szwu.
func _add_sea(map: WorldMapBuilder, noise: FastNoiseLite) -> void:
	var land := TerrainShape.blob(Vector2(HANATAKA), LAND_RADIUS, noise, COAST_WAVES, map.vertices())
	for v: Vector2i in land.keys():
		if not HOME_COAST.has_point(v):
			land.erase(v)
	land.merge(_far_land(map.vertices()))
	TerrainShape.drop_specks(land, WorldMapBuilder.MIN_PATCH)
	var sea := TerrainShape.inverted(land, map.vertices())
	TerrainShape.drop_specks(sea, WorldMapBuilder.MIN_PATCH)
	sea.merge(_inside(PathShape.cells_along(RIVER, RIVER_WIDTH), map.vertices()))
	sea.merge(map.blobs(LAKES, noise))
	map.add_terrain("sea", sea)


## Ląd poza krainą 1: szum o dużych falach daje zatoki i przylądki zamiast ząbków.
func _far_land(bounds: Rect2i) -> Dictionary:
	var waves := FastNoiseLite.new()
	waves.seed = SEED
	waves.frequency = FAR_FREQUENCY
	waves.fractal_octaves = 3
	var land := TerrainShape.blob(Vector2(HANATAKA), FAR_RADIUS, waves, FAR_WAVES, bounds)
	for v: Vector2i in land.keys():
		if HOME_COAST.has_point(v):
			land.erase(v)
	return land


## Drogi z kafelków pod malowaną drogą: teren je omija.
func _add_paths(map: WorldMapBuilder) -> void:
	var door := VILLAGE_DOOR
	var bridge := Vector2i(RIVER[2].x, BRIDGE_ROW + 1)
	map.add_walkway(Rect2i(door + Vector2i.DOWN, Vector2i(2, 4)))
	map.add_path([door + Vector2i(1, 4), Vector2i(48, 87), bridge, Vector2i(70, 90), Vector2i(82, 82), Vector2i(87, 83), Vector2i(89, 87),
			KOHAKU_DOOR + Vector2i(1, 2)] as Array[Vector2i], PATH_WIDTH)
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
