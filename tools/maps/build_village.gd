extends SceneTree
## Buduje mapę wioski Erabara (scenes/world/village.tscn): kręta droga z zachodu na wschód przez mostek
## na strumieniu, owalny rynek ze studnią i straganami, młyn nad strumieniem, sklep starca, chata
## mieszkańców i trzy domy rozrzucone na różnych głębokościach, każdy z własną ścieżką do drzwi;
## ogródki z płotami, huśtawka na wielkim dębie, tablica ogłoszeń, ławki, rabaty, beczki, wóz z sianem,
## latarnie i drogowskaz. Za domami gęsty las i piętrowe góry w górnych rogach, na południu nierówny pas drzew;
## drzewa nie zasłaniają drzwi, wyjść ani mieszkańców. Wyjścia: zachód = dom bohatera, wschód = staw, północ = mapa świata.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_village.gd [-- --force]

const SCENE_PATH := "res://scenes/world/village.tscn"
const WATER_MASK := "res://data/water/village_water.res"
const SIZE := Vector2i(64, 42)
const SEED := 31
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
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
## Strumień: prosty przy mostku i młynie (wierzchołki 11–12), dalej na północ i południe wije się i rozlewa.
const STREAM_X := 11
const STREAM_STRAIGHT := Vector2i(17, 32)
const STREAM_BENDS := Vector2(3.0, 0.24)  ## wychylenie w wierzchołkach, tempo zakrętów na rząd
const STREAM_WIDTH := 2
const STREAM_WIDE := 2  ## o tyle wierzchołków szerszy w rozlewiskach
const STREAM_POOLS := 0.45  ## tempo zmian szerokości na rząd
const BRIDGE := Rect2i(10, 26, 3, 2)
## Kępy terenu: [środek, półosie]. Stawek z zatoką w południowo-wschodnim rogu.
const POND := [[Vector2(56, 33.5), Vector2(4.4, 2.8)], [Vector2(52.5, 35), Vector2(2.6, 1.6)]]
## Piętra gór od najniższego, każde z kęp jak wyżej
const HILLS := [
	[[Vector2(-1, 2), Vector2(3.8, 5)], [Vector2(4, 0), Vector2(3, 3.2)], [Vector2(7, -1), Vector2(3, 2.4)], [Vector2(58, -1), Vector2(9, 4.6)], [Vector2(63, 2), Vector2(4, 5)]],
	[[Vector2(-2, -2), Vector2(5, 5)], [Vector2(62, -2), Vector2(6, 4.6)]],
]
const WOODS := [
	[Vector2(20, 3), Vector2(5, 3.4)], [Vector2(24, 7.5), Vector2(4, 2.2)], [Vector2(31, 3), Vector2(3.6, 3.4)],  # północ
	[Vector2(43.5, 3), Vector2(4.6, 3.4)], [Vector2(49, 7), Vector2(2, 3)], [Vector2(62, 10.5), Vector2(2.6, 2.6)],
	[Vector2(0.5, 13), Vector2(2.2, 4)], [Vector2(1, 21), Vector2(2.4, 2.6)],  # zachód
	[Vector2(2, 39), Vector2(5, 4)], [Vector2(19, 32.5), Vector2(2, 1.6)],  # południowy zachód
	[Vector2(18, 39.5), Vector2(4.5, 2.6)], [Vector2(44, 39.5), Vector2(6, 2.4)],  # południe
	[Vector2(61, 40), Vector2(5, 3.4)], [Vector2(63, 27), Vector2(2.6, 4)],  # wschód
]
## Bez gór i wody: młyn, kamienny dom i ławka przy stawku, każdy z przejściem dookoła.
const OPEN_AREAS: Array[Rect2i] = [Rect2i(2, 9, 8, 9), Rect2i(50, 7, 9, 9), Rect2i(50, 25, 5, 6)]
## Tuż nad dachami bez drzew i kwiatków: wyglądałyby, jakby rosły na dachu.
const ROOF_BACKS: Array[Rect2i] = [
	Rect2i(16, 13, 7, 4), Rect2i(25, 9, 6, 4), Rect2i(39, 7, 10, 5), Rect2i(51, 5, 6, 5), Rect2i(24, 28, 7, 4),
	Rect2i(3, 5, 7, 8),  # skrzydła młyna
]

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
## Mieszkańcy na ulicy i rynku: [scena, przystanki, spojrzenia, od flagi, do flagi]; sklepikarz i mieszkanka stoją we wnętrzach (build_village_rooms.gd).
const NPCS := [
	["man", [Vector2i(31, 25), Vector2i(26, 27), Vector2i(36, 26)], [Vector2i.DOWN, Vector2i.DOWN, Vector2i.UP], "", ""],  # przy studni
	["child", [Vector2i(51, 27), Vector2i(53, 29), Vector2i(47, 29)], [], "", ""],  # przy huśtawce
	["hunter", [Vector2i(32, 35)], [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT], "", ""],  # przed swoją chatą na południu
]
const COTTAGE_DOOR := Vector2i(19, 21)
const SHOP_DOOR := Vector2i(44, 16)
const START := Vector2i(2, 27)
const VINES := 0.2  ## szansa na pnącze na kratce ściany
const PLANTS := 0.25  ## szansa na roślinę na kratce półki
const SHRUB_CHANCE := 0.03
const DECORATION_CHANCE := 0.1


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Village", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	_shape_terrain(map, noise)
	map.paint_ground()
	map.add_living_water(WATER_MASK)
	map.carve_bridge(BRIDGE)
	map.add_bridge_sprite(BRIDGE_SCENE, BRIDGE)
	_add_objects(map)
	var exits := _add_exits(map)
	map.plant_south_edge()  # przed gęstwiną, bo jej podszyt zająłby miejsce i został prosty żywopłot
	map.fill_thicket(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.hang_vines(VINES)
	PlacePainting.dress(map, "village")
	map.plant_shelves(PLANTS)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	map.report_leaks(START, exits)
	map.add_ambience(true)
	map.add_hero(START)
	map.save(SCENE_PATH)
	quit()


## Drogi, woda i góry; kolejność = ważność (późniejsze omijają wcześniejsze, tylko strumień przecina drogę).
func _shape_terrain(map: HillMapBuilder, noise: FastNoiseLite) -> void:
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	for walkway in WALKWAYS:
		map.add_walkway(walkway)
	map.add_plaza(PLAZA_CENTER, PLAZA_RADIUS)
	map.settle_paths()
	map.add_stream(_stream_x, _stream_width)
	for area in OPEN_AREAS:
		map.keep_clear(area)
	map.add_terrain("sea", map.blobs(POND, noise))
	map.add_hills(map.tiers(HILLS, noise))


## Budynki, rzeczy i mieszkańcy; korony drzew ich nie zasłonią.
func _add_objects(map: HillMapBuilder) -> void:
	for area in ROOF_BACKS:
		map.reserve(area)
	for entry: Array in OBJECTS:
		var cell: Vector2i = entry[1]
		var object := map.add_object(OBJ + (entry[0] as String) + ".tscn", cell)
		map.keep_in_view(object.covered_cells())
		map.keep_in_view([cell, cell + Vector2i.DOWN] as Array[Vector2i])
	for npc: Array in NPCS:
		map.add_person(npc)


## Dodaje przejścia; zwraca obszary przejść na brzegu mapy (do sprawdzenia dziur w brzegu).
func _add_exits(map: HillMapBuilder) -> Array[Rect2i]:
	var west := map.edge_area(Vector2i.LEFT)
	var east := map.edge_area(Vector2i.RIGHT)
	var north := map.edge_area(Vector2i.UP)
	map.add_exit("ExitHome", west, HOME_MAP, HOME_ARRIVAL, Vector2i.LEFT)
	map.add_exit("ExitPond", east, POND_MAP, POND_ARRIVAL, Vector2i.RIGHT)
	map.add_exit("ExitWorld", north, WORLD_MAP, WORLD_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitCottage", Rect2i(COTTAGE_DOOR, Vector2i.ONE), COTTAGE_MAP, ROOM_ARRIVAL, Vector2i.UP)
	map.add_exit("ExitShop", Rect2i(SHOP_DOOR, Vector2i.ONE), SHOP_MAP, ROOM_ARRIVAL, Vector2i.UP)
	for exit: Array in [["z domu", west, Vector2i.LEFT], ["znad stawu", east, Vector2i.RIGHT], ["ze świata", north, Vector2i.UP]]:
		var arrival := MapBuilder.arrival_cell(exit[1], exit[2])
		var in_view: Array[Vector2i] = [arrival]
		for i in maxi(exit[1].size.x, exit[1].size.y):
			in_view.append(exit[1].position + (Vector2i(i, 0) if exit[1].size.x > 1 else Vector2i(0, i)))
		map.keep_in_view(in_view)
		print("Przybycie ", exit[0], ": ", arrival, " (obszar ", exit[1], ")")
	return [west, east, north]


## Lewy wierzchołek strumienia w rzędzie `y`: prosty przy mostku, zakręty na końcach mapy.
func _stream_x(y: int) -> int:
	return STREAM_X + signi(STREAM_STRAIGHT.x - y) * roundi(STREAM_BENDS.x * sin(_past_straight(y) * STREAM_BENDS.y))


func _stream_width(y: int) -> int:
	return STREAM_WIDTH + roundi(STREAM_WIDE * absf(sin(_past_straight(y) * STREAM_POOLS)))


## Ile rzędów za prostym odcinkiem strumienia leży rząd `y` (0 = na nim).
func _past_straight(y: int) -> int:
	return maxi(maxi(STREAM_STRAIGHT.x - y, y - STREAM_STRAIGHT.y), 0)
