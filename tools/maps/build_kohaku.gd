extends SceneTree
## Buduje mapę miasteczka Kohaku (scenes/world/kohaku.tscn) u stóp korzenia: ściana korzenia
## w północno-zachodnim rogu i wzdłuż zachodu, wejście do sztolni w korzeniu, droga przez owalny rynek z karczmą,
## strumień z mostkiem i domy na różnych głębokościach. Wyjścia: południe = mapa świata,
## brama w korzeniu = sztolnia (otwiera ją Sztygar), wschód = droga do stolicy pod korzeniem (build_passage.gd; otwiera ją strażnik po Starym Odyńcu), drzwi karczmy = wnętrze (build_village_rooms.gd). Domy i sprzęty tymczasowo z Erabary (art/TODO.md).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_kohaku.gd [-- --force]

const SCENE_PATH := "res://scenes/world/kohaku.tscn"
const WATER_MASK := "res://data/water/kohaku_water.res"
const SIZE := Vector2i(56, 38)
const SEED := 47
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const OBJ := "res://scenes/world/objects/village/"
const ROOT_GATE := "res://scenes/world/objects/world/root_gate_site.tscn"

const PASSAGE_MAP := "res://scenes/world/passage.tscn"
const PASSAGE_ARRIVAL := Vector2i(8, 22)  # przy lewym wylocie w korzeniu (build_passage.gd wypisuje tę kratkę)
const WORLD_MAP := "res://scenes/world/world.tscn"
const WORLD_ARRIVAL := Vector2i(91, 86)  # pod miasteczkiem na mapie świata (build_world.gd)
const HOLLOW_MAP := "res://scenes/world/hollow.tscn"
const HOLLOW_ARRIVAL := Vector2i(32, 46)  # tuż za bramą (build_hollow.gd)
const LOCKED_HOLLOW := "res://data/dialogues/locked_hollow.tres"
const HOLLOW_FLAG := "quest_boar"  ## bramę otwiera Sztygar
const BARRICADE := "res://scenes/world/objects/mine/barricade.tscn"  ## znika, gdy Sztygar otworzy bramę
const INN_MAP := "res://scenes/world/inn.tscn"
const INN_ARRIVAL := Vector2i(7, 14)  # tuż za drzwiami (build_village_rooms.gd)
const INN_DOOR := Vector2i(27, 17)
const CAPITAL_FLAG := "capital_road_open"  ## drogę otwiera strażnik (data/talks/guard.tres)
const LOCKED_CAPITAL := "res://data/dialogues/locked_capital_road.tres"

const GATE_COLUMN := 8
const GATE_ROWS := Vector2i(6, 18)  ## w tych rzędach leży stopa ściany korzenia z bramą sztolni
## Korzeń: [środek, półosie].
const ROOT := [[Vector2(4, 1), Vector2(13, 10)], [Vector2(17, -2), Vector2(8, 5.5)], [Vector2(-1, 18), Vector2(3.6, 13)], [Vector2(-1, 34), Vector2(5, 6)]]
## Oś korzenia dla malarza kory: schodzi z północy i skręca wzdłuż zachodniego brzegu; druga odnoga
## wznosi się na północny wschód i znika za lasem.
const ROOT_AXES := [[[Vector2(22, -8), Vector2(9, 1), Vector2(0, 9), Vector2(-4, 20), Vector2(-3, 32), Vector2(-1, 44)], 13.0, 9.0],
	[[Vector2(34, -9), Vector2(24, -3), Vector2(14, 1)], 9.0, 10.0]]
## Drogi poza odcinkiem od bramy (ten zaczyna się pod nią, a jej rząd zależy od kształtu korzenia).
const PATHS := [
	[Vector2i(14, 21), Vector2i(20, 23), Vector2i(26, 22), Vector2i(33, 23), Vector2i(40, 23), Vector2i(46, 25),
		Vector2i(52, 23), Vector2i(58, 23)],  # główna droga do stolicy
	[Vector2i(20, 23), Vector2i(18, 27), Vector2i(19, 31)],  # do drewnianego domu
	[Vector2i(41, 23), Vector2i(45, 19), Vector2i(47, 15)],  # do kamiennego domu
	[Vector2i(27, 23), Vector2i(28, 28), Vector2i(27, 33), Vector2i(28, 46)],  # na południe, na mapę świata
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
## Jedno piętro: ciągła ściana za kamiennym domem, bez półek, które wyglądałyby na przejście.
const HILLS := [
	[[Vector2(56, -1), Vector2(11, 10)]],
]
const WOODS := [
	[Vector2(22, 5), Vector2(4.5, 2.6)], [Vector2(27, 1), Vector2(4, 3.4)], [Vector2(18, 9), Vector2(2.4, 3)],  # u stóp korzenia
	[Vector2(30, 5), Vector2(3.6, 3)], [Vector2(47, 1), Vector2(2.4, 2)],
	[Vector2(55, 14), Vector2(3, 4)], [Vector2(55, 31), Vector2(3, 3.6)], [Vector2(55, 36), Vector2(4, 3)],
	[Vector2(8, 34), Vector2(5, 3.6)], [Vector2(21, 36), Vector2(4, 2.6)], [Vector2(33, 36), Vector2(3, 2.6)], [Vector2(41, 1), Vector2(4, 3.4)], [Vector2(40, 37), Vector2(4, 2.4)],
	[Vector2(8, 27), Vector2(2.6, 2.4)],
]
## Drzewko zasłania bok skał przy drodze, gdzie trawiasta półka wyglądałaby na wejście.
const SCREEN_TREE := Vector2i(44, 3)
## Drzewa na wzgórzu za kamiennym domem: widać, że to tło, a nie droga.
const HILL_TREES := [["tree_round", Vector2i(48, 2)], ["tree_oak", Vector2i(51, 1)], ["tree_round", Vector2i(54, 2)], ["bush_round", Vector2i(50, 3)]]
## Bez gór i wody: kamienny dom z przejściem dookoła; równa granica prostuje też stopę skarpy.
const OPEN_AREAS: Array[Rect2i] = [Rect2i(43, 7, 14, 9)]
## Tuż nad dachami bez drzew i kwiatków.
const ROOF_BACKS: Array[Rect2i] = [
	Rect2i(22, 7, 10, 7), Rect2i(43, 4, 7, 5), Rect2i(15, 22, 7, 4), Rect2i(42, 24, 9, 4),
]

const BRIDGE_SCENE := OBJ + "bridge.tscn"
## Obiekty: [scena, kratka]. Domy stoją na kratce drzwi, reszta na kratce u podstawy.
const OBJECTS := [
	["inn_house", Vector2i(27, 17)],  # karczma (drzwi w INN_DOOR)
	["house_thatched", Vector2i(18, 29)],
	["house_jeweller", Vector2i(46, 12)],
	["house_miners", Vector2i(46, 31)],
	["resin_tree", Vector2i(9, 22)],  # zbieraczka żywicy zagląda do wiaderek
	["resin_tree", Vector2i(10, 26)],
	["well", Vector2i(23, 21)],
	["market_stall", Vector2i(32, 19)],  # przyszłe suszarnie bursztynu
	["amber_stall", Vector2i(19, 18)],
	["barrels", Vector2i(14, 18)],
	["lantern", Vector2i(22, 18)],
	["lantern", Vector2i(33, 26)],
	["lantern", Vector2i(12, 18)],
	["bench", Vector2i(16, 26)],
	["hay_cart", Vector2i(24, 29)],
	["flower_bed", Vector2i(32, 29)],
	["flower_bed", Vector2i(50, 18)],
	["fence", Vector2i(12, 29)],
	["../mine/ore_cart", Vector2i(12, 15)],  # przed sztolnią
	["../mine/amber_crates", Vector2i(13, 13)],
	["../mine/campfire", Vector2i(6, 18)],
	["../mine/drying_rack", Vector2i(16, 14)],
]
## Postacie: [scena, kratka].
const FREED := "old_boar_defeated"
## Mieszkańcy: [scena, przystanki, spojrzenia, od flagi, do flagi]. Chodzi tylko ten, kto ma po co
## (bawiące się dzieci, noszący żywicę i bursztyn, kura); reszta stoi tam, gdzie pracuje albo na co patrzy.
const PEOPLE := [
	["amber_keeper", [Vector2i(18, 19)], [Vector2i.DOWN], "", ""],
	["foreman", [Vector2i(10, 14)], [Vector2i.DOWN], "", ""],
	["miner_man", [Vector2i(4, 18)], [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN], "", FREED],
	["miner_woman", [Vector2i(7, 18)], [Vector2i.LEFT, Vector2i.LEFT, Vector2i.UP], "", FREED],
	["guard", [Vector2i(52, 21)], [Vector2i.LEFT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT], "", ""],
	["bard", [Vector2i(25, 20)], [Vector2i.DOWN, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT], "", ""],
	["grandmother", [Vector2i(21, 21)], [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN], "", ""],  # po wodę do studni
	["baker", [Vector2i(29, 19)], [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.DOWN], "", ""],  # przy swoim straganie
	["peddler", [Vector2i(20, 19)], [Vector2i.UP, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN], "", ""],  # czeka na bursztyn przy straganie
	["swordsman", [Vector2i(45, 21)], [Vector2i.LEFT, Vector2i.DOWN, Vector2i.LEFT], "", ""],
	["hooded", [Vector2i(50, 26)], [Vector2i.LEFT, Vector2i.DOWN], "", ""],
	["girl", [Vector2i(27, 25), Vector2i(23, 24), Vector2i(27, 23), Vector2i(30, 25)], [], "", ""],
	["boy", [Vector2i(28, 25), Vector2i(24, 24), Vector2i(28, 23), Vector2i(31, 25)], [], "", ""],  # goni dziewczynkę
	["dog", [Vector2i(30, 21)], [Vector2i.RIGHT, Vector2i.UP, Vector2i.RIGHT], "", ""],  # czeka na bułki i patrzy na wschodnią drogę
	["cat", [Vector2i(40, 26)], [Vector2i.DOWN, Vector2i.LEFT, Vector2i.DOWN], "", ""],
	["hen", [Vector2i(14, 25), Vector2i(12, 27), Vector2i(14, 27)], [Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT], "", ""],
	["resin_collector", [Vector2i(13, 23), Vector2i(17, 20), Vector2i(13, 26)], [Vector2i.LEFT, Vector2i.UP, Vector2i.LEFT], "", ""],  # od drzew z żywicą do straganu
	["miner_man", [Vector2i(10, 16), Vector2i(16, 19)], [Vector2i.RIGHT, Vector2i.UP], FREED, ""],  # nosi bursztyn z wózka na stragan
	["miner_woman", [Vector2i(27, 20)], [Vector2i.UP, Vector2i.LEFT, Vector2i.UP], FREED, ""],
]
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
	_shape_terrain(map, noise, gate)
	map.paint_ground()
	map.add_living_water(WATER_MASK)
	PlacePainting.dress(map, "kohaku", ROOT_AXES)
	map.open_cell(gate)
	map.carve_bridge(BRIDGE)
	map.add_bridge_sprite(BRIDGE_SCENE, BRIDGE)
	_add_objects(map, gate)
	var exits := _add_exits(map, gate)
	map.place_nature("tree_young", SCREEN_TREE)
	for tree: Array in HILL_TREES:
		map.add_object(WangMapBuilder.NATURE_DIR + (tree[0] as String) + ".tscn", tree[1])  # stoi na skale, więc bez pytania o wolną kratkę
	map.plant_south_edge()
	map.fill_thicket(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var start := MapBuilder.arrival_cell(exits[0], Vector2i.DOWN)
	map.report_leaks(start, exits)
	print("Sztolnia: ", gate, "; przybycie ze świata: ", start, "; ze stolicy: ", MapBuilder.arrival_cell(exits[1], Vector2i.RIGHT))
	map.add_ambience(true)
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


## Drogi, woda i góry; korzeń już stoi, więc drogi go omijają.
func _shape_terrain(map: HillMapBuilder, noise: FastNoiseLite, gate: Vector2i) -> void:
	var from_gate: Array[Vector2i] = [gate + Vector2i(1, 2), Vector2i(10, 19), Vector2i(14, 21)]
	map.add_path(from_gate, PATH_WIDTH)
	map.add_walkway(Rect2i(gate + Vector2i.DOWN, Vector2i(2, 3)))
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


func _add_objects(map: HillMapBuilder, gate: Vector2i) -> void:
	for area in ROOF_BACKS:
		map.reserve(area)
	map.keep_in_view(map.add_object(ROOT_GATE, gate).covered_cells())
	map.add_bridge_sprite_at(BARRICADE, gate)
	map.keep_in_view([gate, gate + Vector2i.DOWN, gate + Vector2i.DOWN * 2] as Array[Vector2i])
	for entry: Array in OBJECTS:
		var cell: Vector2i = entry[1]
		var object := map.add_object(OBJ + (entry[0] as String) + ".tscn", cell)
		map.keep_in_view(object.covered_cells())
		map.keep_in_view([cell, cell + Vector2i.DOWN] as Array[Vector2i])
	for person: Array in PEOPLE:
		map.add_person(person)


## Dodaje przejścia; zwraca obszary przejść na brzegu mapy (do sprawdzenia dziur w brzegu).
func _add_exits(map: HillMapBuilder, gate: Vector2i) -> Array[Rect2i]:
	var east := map.edge_area(Vector2i.RIGHT)
	var south := map.edge_area(Vector2i.DOWN)
	map.add_exit("ExitWorld", south, WORLD_MAP, WORLD_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitHollow", Rect2i(gate, Vector2i.ONE), HOLLOW_MAP, HOLLOW_ARRIVAL, Vector2i.UP, LOCKED_HOLLOW, HOLLOW_FLAG)
	map.add_exit("ExitInn", Rect2i(INN_DOOR, Vector2i.ONE), INN_MAP, INN_ARRIVAL, Vector2i.UP)
	map.add_exit("ExitCapital", east, PASSAGE_MAP, PASSAGE_ARRIVAL, Vector2i.UP, LOCKED_CAPITAL, CAPITAL_FLAG)
	return [south, east]


func _stream_x(y: int) -> int:
	var past := maxi(maxi(STREAM_STRAIGHT.x - y, y - STREAM_STRAIGHT.y), 0)
	return STREAM_X + signi(STREAM_STRAIGHT.x - y) * roundi(STREAM_BENDS.x * sin(past * STREAM_BENDS.y))
