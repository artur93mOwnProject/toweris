extends SceneTree
## Buduje mapę wioski Erabara (scenes/world/village.tscn): kręta droga z zachodu na wschód przez mostek
## na strumieniu, owalny rynek ze studnią i straganami, młyn nad strumieniem, sklep starca, chata
## mieszkańców i trzy domy rozrzucone na różnych głębokościach, każdy z własną ścieżką do drzwi;
## ogródki z płotami, huśtawka na wielkim dębie, tablica ogłoszeń, ławki, rabaty, beczki, wóz z sianem,
## latarnie i drogowskaz. Wokół las; wyjścia: zachód = dom bohatera, wschód = staw, północ = mapa świata.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_village.gd [-- --force]

const SCENE_PATH := "res://scenes/world/village.tscn"
const WATER_MASK := "res://data/water/village_water.res"
const SIZE := Vector2i(64, 42)
const SEED := 31
const OBJ := "res://scenes/world/objects/village/"

const HOME_MAP := "res://scenes/world/home.tscn"
const HOME_ARRIVAL := Vector2i(34, 16)  # na mapie domu: wschodni brzeg, ścieżka do wioski (build_home.gd: kratki przejścia 35,15–18)
const POND_MAP := "res://scenes/world/pond.tscn"
const POND_ARRIVAL := Vector2i(1, 11)  # zachodni brzeg stawu (build_pond.gd wypisuje tę kratkę)
const WORLD_MAP := "res://scenes/world/world.tscn"
const WORLD_ARRIVAL := Vector2i(40, 83)  # pod ikoną wioski na mapie świata (build_world.gd)
const SHOP_MAP := "res://scenes/world/shop.tscn"
const COTTAGE_MAP := "res://scenes/world/cottage.tscn"
const ROOM_ARRIVAL := Vector2i(7, 14)  # we wnętrzach tuż za drzwiami (build_village_rooms.gd); ulica przed drzwiami: kratka pod drzwiami w ROOMS

## Kręte ścieżki przez punkty kontrolne w wierzchołkach siatki (punkt poza mapą = wyjście za krawędź).
## Pierwsza prosta przy mostku (x 8–15), potem droga się wije.
const PATHS := [
	[Vector2i(-2, 27), Vector2i(8, 27), Vector2i(15, 27), Vector2i(20, 26), Vector2i(27, 23), Vector2i(34, 25),
		Vector2i(42, 22), Vector2i(50, 19), Vector2i(58, 17), Vector2i(66, 17)],  # główna droga
	[Vector2i(8, 27), Vector2i(7, 23), Vector2i(6, 20)],  # do młyna
	[Vector2i(30, 21), Vector2i(29, 19), Vector2i(28, 17)],  # z rynku do ochry
	[Vector2i(42, 22), Vector2i(43, 19), Vector2i(44, 17)],  # do sklepu
	[Vector2i(51, 19), Vector2i(53, 16), Vector2i(54, 14)],  # do kamiennego domu
	[Vector2i(31, 28), Vector2i(32, 32), Vector2i(29, 36), Vector2i(26, 37)],  # na południe do drewnianego domu
	[Vector2i(38, 24), Vector2i(36, 18), Vector2i(37, 9), Vector2i(37, -2)],  # w świat (północ)
]
const PATH_WIDTH := 3.0
## Odcinki pod drzwiami: 2 wierzchołki szerokości = pełna kratka dokładnie pod drzwiami (3 rzędy w dół od drzwi),
## żeby ścieżka była wyśrodkowana na wejściu; wyższe ścieżki kończą się na tych odcinkach.
const WALKWAYS: Array[Rect2i] = [
	Rect2i(6, 17, 2, 4),  # młyn (drzwi 6,16)
	Rect2i(19, 22, 2, 4),  # chata mieszkańców (drzwi 19,21)
	Rect2i(28, 17, 2, 3),  # ochra (drzwi 28,16)
	Rect2i(44, 17, 2, 3),  # sklep (drzwi 44,16)
	Rect2i(54, 14, 2, 3),  # kamienny dom (drzwi 54,13)
	Rect2i(27, 36, 2, 3),  # drewniany dom (drzwi 27,35)
]
const PLAZA_CENTER := Vector2i(34, 25)
const PLAZA_RADIUS := Vector2i(8, 4)
## Strumień: stały przy mostku (wierzchołki 11–12), dalej lekko meandruje.
const STREAM_X := 11
const STREAM_STRAIGHT := Vector2i(16, 36)
const STREAM_WIDTH := 2
const BRIDGE := Rect2i(10, 26, 3, 2)
const POND_CENTER := Vector2i(56, 33)  # mały staw w południowo-wschodnim rogu
const POND_RADIUS := Vector2i(4, 3)

const BRIDGE_SCENE := OBJ + "bridge.tscn"
## Obiekty: [scena, kratka]. Domy stoją na kratce drzwi, reszta na kratce u podstawy.
const OBJECTS := [
	["windmill", Vector2i(6, 16)],
	["house_red", Vector2i(19, 21)],  # chata mieszkańców
	["house_ochre", Vector2i(28, 16)],
	["shop", Vector2i(44, 16)],
	["house_stone", Vector2i(54, 13)],
	["house_wood", Vector2i(27, 35)],
	["well", Vector2i(34, 25)],
	["market_stall", Vector2i(28, 22)],
	["market_stall", Vector2i(40, 22)],
	["bench", Vector2i(46, 28)],  # ławki na trawie przy dębie, nie na drodze
	["bench", Vector2i(52, 29)],
	["notice_board", Vector2i(24, 22)],
	["signpost", Vector2i(14, 29)],
	["lantern", Vector2i(23, 27)],
	["lantern", Vector2i(26, 28)],
	["lantern", Vector2i(42, 25)],
	["lantern", Vector2i(13, 25)],
	["flower_bed", Vector2i(23, 19)],
	["flower_bed", Vector2i(46, 20)],
	["flower_bed", Vector2i(35, 30)],
	["flower_bed", Vector2i(16, 24)],
	["swing_oak", Vector2i(49, 26)],
	["barrels", Vector2i(49, 16)],
	["hay_cart", Vector2i(21, 35)],
	["garden_plot", Vector2i(37, 34)],
	["garden_plot", Vector2i(42, 34)],
	["fence", Vector2i(36, 32)],  # ogródki: jeden ciągły płot za grządkami (bez przerw)
	["fence", Vector2i(39, 32)],
	["fence", Vector2i(42, 32)],
]
## Mieszkańcy na ulicy i rynku: [scena, kratka]; sklepikarz i mieszkanka stoją we wnętrzach (build_village_rooms.gd).
const NPCS := [
	["res://scenes/world/npcs/man.tscn", Vector2i(31, 25)],  # przy studni
	["res://scenes/world/npcs/child.tscn", Vector2i(51, 27)],  # przy huśtawce
	["res://scenes/world/npcs/hunter.tscn", Vector2i(32, 35)],  # przed swoją chatą na południu
]
## Pojedyncze drzewa w środku wsi (poza losowymi).
const TREES: Array[Vector2i] = [Vector2i(17, 31), Vector2i(46, 38), Vector2i(58, 28), Vector2i(31, 13)]
const COTTAGE_DOOR := Vector2i(19, 21)
const SHOP_DOOR := Vector2i(44, 16)
const START := Vector2i(2, 27)
const CORE := Rect2i(14, 12, 46, 27)  # środek wsi: bez losowych drzew
const WINDMILL_CLEARING := Rect2i(3, 9, 7, 10)  # sieci młyna nie sięgają strumienia (wierzchołek 11)
const TREE_CHANCE := 0.8
const SHRUB_CHANCE := 0.03
const DECORATION_CHANCE := 0.07


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := VillageMapBuilder.new("Village", SIZE, SEED)
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	for walkway in WALKWAYS:
		map.add_walkway(walkway)
	map.add_plaza(PLAZA_CENTER, PLAZA_RADIUS)
	map.add_stream(_stream_x, STREAM_WIDTH)
	map.add_pond(POND_CENTER, POND_RADIUS)
	map.paint_ground()
	map.add_living_water(WATER_MASK)
	map.carve_bridge(BRIDGE)
	map.add_bridge_sprite(BRIDGE_SCENE, BRIDGE)
	map.reserve(CORE)
	map.reserve(WINDMILL_CLEARING)
	for entry: Array in OBJECTS:
		map.add_object(OBJ + (entry[0] as String) + ".tscn", entry[1])
	for npc: Array in NPCS:
		map.add_object(npc[0], npc[1])
	for tree_cell in TREES:
		map.place_nature("tree_oak", tree_cell)
	map.forest_border()
	map.scatter_nature_trees(Rect2i(3, 3, SIZE.x - 6, SIZE.y - 6), TREE_CHANCE)
	map.seal_border()
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var west := map.edge_area(Vector2i.LEFT)
	var east := map.edge_area(Vector2i.RIGHT)
	map.add_exit("ExitHome", west, HOME_MAP, HOME_ARRIVAL, Vector2i.LEFT)
	var north := map.edge_area(Vector2i.UP)
	map.add_exit("ExitPond", east, POND_MAP, POND_ARRIVAL, Vector2i.RIGHT)
	map.add_exit("ExitWorld", north, WORLD_MAP, WORLD_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitCottage", Rect2i(COTTAGE_DOOR, Vector2i.ONE), COTTAGE_MAP, ROOM_ARRIVAL, Vector2i.UP)
	map.add_exit("ExitShop", Rect2i(SHOP_DOOR, Vector2i.ONE), SHOP_MAP, ROOM_ARRIVAL, Vector2i.UP)
	map.report_leaks(START, [west, east, north] as Array[Rect2i])
	print("Przybycie z domu: ", MapBuilder.arrival_cell(west, Vector2i.LEFT), " (obszar ", west, ")")
	print("Przybycie ze stawu: ", MapBuilder.arrival_cell(east, Vector2i.RIGHT), " (obszar ", east, ")")
	print("Przybycie ze świata: ", MapBuilder.arrival_cell(north, Vector2i.UP), " (obszar ", north, ")")
	map.add_ambience()
	map.add_hero(START)
	map.save(SCENE_PATH)
	quit()


## Lewy wierzchołek strumienia w rzędzie `y`: prosty przy mostku, meandruje na końcach mapy.
func _stream_x(y: int) -> int:
	if y < STREAM_STRAIGHT.x:
		return STREAM_X + roundi(2.0 * sin((STREAM_STRAIGHT.x - y) * 0.22))
	if y > STREAM_STRAIGHT.y:
		return STREAM_X - roundi(2.0 * sin((y - STREAM_STRAIGHT.y) * 0.22))
	return STREAM_X
