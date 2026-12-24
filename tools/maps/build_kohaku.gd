extends SceneTree
## Buduje mapę miasteczka Kohaku (scenes/world/kohaku.tscn) za tunelem pod korzeniem: ściana korzenia
## w północno-zachodnim rogu i wzdłuż zachodu, wylot tunelu, droga przez owalny rynek z karczmą,
## strumień ze źródeł spod korzenia z mostkiem i domy na różnych głębokościach. Wyjścia: tunel = mapa świata,
## wschód = droga do stolicy (na razie zamknięta), drzwi karczmy = wnętrze (build_village_rooms.gd). Domy i sprzęty tymczasowo z Erabary (art/TODO.md).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_kohaku.gd [-- --force]

const SCENE_PATH := "res://scenes/world/kohaku.tscn"
const WATER_MASK := "res://data/water/kohaku_water.res"
const SIZE := Vector2i(56, 38)
const SEED := 47
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const OBJ := "res://scenes/world/objects/village/"
const ROOT_GATE := "res://scenes/world/objects/world/root_gate.tscn"

const WORLD_MAP := "res://scenes/world/world.tscn"
const WORLD_ARRIVAL := Vector2i(94, 81)  # pod przejściem na mapie świata (build_world.gd)
const INN_MAP := "res://scenes/world/inn.tscn"
const INN_ARRIVAL := Vector2i(7, 14)  # tuż za drzwiami (build_village_rooms.gd)
const INN_DOOR := Vector2i(27, 17)
const HOLLOW_MAP := "res://scenes/world/hollow.tscn"
const HOLLOW_ARRIVAL := Vector2i(32, 46)  # tuż za wejściem (build_hollow.gd)
const LOCKED_HOLLOW := "res://data/dialogues/locked_hollow.tres"
const LOCKED_CAPITAL := "res://data/dialogues/locked_capital_road.tres"

const GATE_COLUMN := 8
const HOLLOW_COLUMN := 14  ## wylot sztolni bursztynu, w tej samej ścianie co tunel
const HOLLOW_ROWS := Vector2i(4, 16)
const GATE_ROWS := Vector2i(6, 18)  ## w tych rzędach leży stopa ściany korzenia z tunelem
## Korzeń: [środek, półosie].
const ROOT := [[Vector2(4, 1), Vector2(13, 10)], [Vector2(-1, 18), Vector2(3.6, 13)], [Vector2(-1, 34), Vector2(5, 6)]]
## Drogi poza odcinkiem od tunelu (ten zaczyna się pod wylotem, którego rząd zależy od kształtu korzenia).
const PATHS := [
	[Vector2i(14, 21), Vector2i(20, 23), Vector2i(26, 22), Vector2i(33, 23), Vector2i(40, 23), Vector2i(46, 25),
		Vector2i(52, 23), Vector2i(58, 23)],  # główna droga do stolicy
	[Vector2i(20, 23), Vector2i(18, 27), Vector2i(19, 31)],  # do drewnianego domu
	[Vector2i(41, 23), Vector2i(45, 19), Vector2i(47, 15)],  # do kamiennego domu
	[Vector2i(41, 23), Vector2i(44, 29), Vector2i(47, 33)],  # do czerwonego domu
]
const PATH_WIDTH := 3.0
## Pełne kratki pod drzwiami (jak w build_village.gd).
const WALKWAYS: Array[Rect2i] = [
	Rect2i(27, 18, 2, 4),  # karczma (drzwi 27,17)
	Rect2i(18, 30, 2, 2),  # drewniany dom (drzwi 18,29)
	Rect2i(46, 13, 2, 3),  # kamienny dom (drzwi 46,12)
	Rect2i(46, 32, 2, 2),  # czerwony dom (drzwi 46,31)
]
const PLAZA_CENTER := Vector2i(25, 22)
const PLAZA_RADIUS := Vector2i(7, 3)
const STREAM_X := 36
const STREAM_STRAIGHT := Vector2i(19, 27)
const STREAM_BENDS := Vector2(2.6, 0.27)  ## wychylenie w wierzchołkach, tempo zakrętów na rząd
const STREAM_WIDTH := 2
const BRIDGE := Rect2i(35, 22, 3, 2)
const HILLS := [
	[[Vector2(55, 1), Vector2(10, 6)], [Vector2(46, -1), Vector2(6, 3.4)], [Vector2(56, 36), Vector2(4, 4)]],
	[[Vector2(57, -2), Vector2(7, 5)]],
]
const WOODS := [
	[Vector2(22, 2), Vector2(5, 3.6)], [Vector2(30, 5), Vector2(3.6, 3)], [Vector2(42, 3), Vector2(3, 3)],
	[Vector2(55, 14), Vector2(3, 4)], [Vector2(55, 31), Vector2(3, 3.6)],
	[Vector2(8, 34), Vector2(5, 3.6)], [Vector2(28, 36), Vector2(6, 2.8)], [Vector2(40, 37), Vector2(4, 2.4)],
	[Vector2(8, 27), Vector2(2.6, 2.4)],
]
## Bez gór i wody: kamienny dom z przejściem dookoła.
const OPEN_AREAS: Array[Rect2i] = [Rect2i(42, 7, 9, 9)]
## Tuż nad dachami bez drzew i kwiatków.
const ROOF_BACKS: Array[Rect2i] = [
	Rect2i(24, 9, 7, 5), Rect2i(43, 4, 7, 5), Rect2i(15, 22, 7, 4), Rect2i(42, 24, 9, 4),
]

const BRIDGE_SCENE := OBJ + "bridge.tscn"
## Obiekty: [scena, kratka]. Domy stoją na kratce drzwi, reszta na kratce u podstawy.
const OBJECTS := [
	["inn_house", Vector2i(27, 17)],  # karczma (drzwi w INN_DOOR)
	["house_wood", Vector2i(18, 29)],
	["house_stone", Vector2i(46, 12)],
	["house_red", Vector2i(46, 31)],
	["well", Vector2i(23, 21)],
	["market_stall", Vector2i(32, 19)],  # przyszłe suszarnie bursztynu
	["market_stall", Vector2i(19, 18)],
	["barrels", Vector2i(21, 16)],
	["lantern", Vector2i(24, 18)],
	["lantern", Vector2i(33, 26)],
	["lantern", Vector2i(12, 18)],
	["bench", Vector2i(22, 18)],
	["hay_cart", Vector2i(24, 29)],
	["flower_bed", Vector2i(30, 27)],
	["flower_bed", Vector2i(43, 17)],
	["fence", Vector2i(12, 29)],
]
## Postacie: [scena, kratka].
const NPCS := [["amber_keeper", Vector2i(18, 19)], ["woodcutter", Vector2i(22, 30)]]
const VINES := 0.2
const PLANTS := 0.25
const SHRUB_CHANCE := 0.03
const DECORATION_CHANCE := 0.1


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Kohaku", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_terrain("root", map.blobs(ROOT, noise))
	var gate := Vector2i(GATE_COLUMN, map.terrain_foot("root", GATE_COLUMN, GATE_ROWS))
	var hollow := Vector2i(HOLLOW_COLUMN, map.terrain_foot("root", HOLLOW_COLUMN, HOLLOW_ROWS))
	_shape_terrain(map, noise, gate, hollow)
	map.paint_ground()
	map.add_living_water(WATER_MASK)
	map.open_cell(gate)
	map.open_cell(hollow)
	map.carve_bridge(BRIDGE)
	map.add_bridge_sprite(BRIDGE_SCENE, BRIDGE)
	_add_objects(map, [gate, hollow])
	var exits := _add_exits(map, gate, hollow)
	map.plant_south_edge()
	map.fill_thicket(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.hang_vines(VINES)
	map.plant_shelves(PLANTS)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var start := gate + Vector2i.DOWN
	map.report_leaks(start, exits)
	print("Sztolnia: ", hollow)
	print("Tunel: ", gate, "; przybycie ze świata: ", start)
	map.add_ambience(true)
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


## Drogi, woda i góry; korzeń już stoi, więc drogi go omijają.
func _shape_terrain(map: HillMapBuilder, noise: FastNoiseLite, gate: Vector2i, hollow: Vector2i) -> void:
	var from_gate: Array[Vector2i] = [gate + Vector2i(1, 2), Vector2i(10, 19), Vector2i(14, 21)]
	map.add_path(from_gate, PATH_WIDTH)
	map.add_walkway(Rect2i(gate + Vector2i.DOWN, Vector2i(2, 3)))
	map.add_walkway(Rect2i(hollow + Vector2i.DOWN, Vector2i(2, 21 - hollow.y)))
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	for walkway in WALKWAYS:
		map.add_walkway(walkway)
	map.add_plaza(PLAZA_CENTER, PLAZA_RADIUS)
	map.settle_paths()
	map.add_stream(_stream_x, func(_y: int) -> int: return STREAM_WIDTH)
	for area in OPEN_AREAS:
		map.keep_clear(area)
	map.add_hills(map.tiers(HILLS, noise))


func _add_objects(map: HillMapBuilder, gates: Array[Vector2i]) -> void:
	for area in ROOF_BACKS:
		map.reserve(area)
	for gate in gates:
		map.keep_in_view(map.add_object(ROOT_GATE, gate).covered_cells())
		map.keep_in_view([gate, gate + Vector2i.DOWN, gate + Vector2i.DOWN * 2] as Array[Vector2i])
	for npc: Array in NPCS:
		map.add_object("res://scenes/world/npcs/%s.tscn" % npc[0], npc[1])
		map.keep_in_view([npc[1], npc[1] + Vector2i.DOWN] as Array[Vector2i])
	for entry: Array in OBJECTS:
		var cell: Vector2i = entry[1]
		var object := map.add_object(OBJ + (entry[0] as String) + ".tscn", cell)
		map.keep_in_view(object.covered_cells())
		map.keep_in_view([cell, cell + Vector2i.DOWN] as Array[Vector2i])


## Dodaje przejścia; zwraca obszary przejść na brzegu mapy (do sprawdzenia dziur w brzegu).
func _add_exits(map: HillMapBuilder, gate: Vector2i, hollow: Vector2i) -> Array[Rect2i]:
	var east := map.edge_area(Vector2i.RIGHT)
	map.add_exit("ExitTunnel", Rect2i(gate, Vector2i.ONE), WORLD_MAP, WORLD_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitHollow", Rect2i(hollow, Vector2i.ONE), HOLLOW_MAP, HOLLOW_ARRIVAL, Vector2i.UP, LOCKED_HOLLOW, "quest_amber")
	map.add_exit("ExitInn", Rect2i(INN_DOOR, Vector2i.ONE), INN_MAP, INN_ARRIVAL, Vector2i.UP)
	map.add_exit("ExitCapital", east, "", Vector2i.ZERO, Vector2i.LEFT, LOCKED_CAPITAL)
	return [east]


func _stream_x(y: int) -> int:
	var past := maxi(maxi(STREAM_STRAIGHT.x - y, y - STREAM_STRAIGHT.y), 0)
	return STREAM_X + signi(STREAM_STRAIGHT.x - y) * roundi(STREAM_BENDS.x * sin(past * STREAM_BENDS.y))
