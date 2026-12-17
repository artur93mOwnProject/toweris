extends SceneTree
## Buduje mapę wioski Erabara (scenes/world/village.tscn): główna ulica ze wschodu na zachód,
## rynek ze studnią, sklep starca, chata mieszkańców i trzy domy, strumień z mostkiem,
## płot, beczki, wóz z sianem, latarnie i drogowskaz. Wokół las; wyjścia: zachód = dom bohatera,
## wschód = staw (na razie zamknięte).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_village.gd [-- --force]

const SCENE_PATH := "res://scenes/world/village.tscn"
const SIZE := Vector2i(54, 34)
const SEED := 23
const OBJ := "res://scenes/world/objects/village/"

const HOME_MAP := "res://scenes/world/home.tscn"
const HOME_ARRIVAL := Vector2i(34, 16)  # na mapie domu: wschodni brzeg, ścieżka do wioski (build_home.gd: kratki przejścia 35,15–18)
const LOCKED_CHORES := "res://data/dialogues/locked_chores.tres"
const SHOP_MAP := "res://scenes/world/shop.tscn"
const COTTAGE_MAP := "res://scenes/world/cottage.tscn"
const ROOM_ARRIVAL := Vector2i(7, 14)  # we wnętrzach tuż za drzwiami (build_village_rooms.gd); ulica przed drzwiami: kratka pod drzwiami w ROOMS

## Ulica: wierzchołki siatki, więc 3 rzędy wierzchołków = 2 pełne rzędy kratek (21–22) i po rzędzie ścieżki przy brzegach.
const STREET := Rect2i(0, 21, 55, 3)
const PLAZA := Rect2i(25, 21, 13, 9)  # rynek pod sklepem
const LANE := Rect2i(14, 29, 12, 3)  # boczna dróżka pod chatą z drewna
## Strumień: stały przy mostku (wierzchołki 11–12), dalej lekko meandruje.
const STREAM_X := 11
const STREAM_STRAIGHT := Vector2i(14, 32)
const STREAM_WIDTH := 2
const BRIDGE := Rect2i(10, 21, 3, 2)

const BRIDGE_SCENE := OBJ + "bridge.tscn"
## Obiekty: [scena, kratka]. Domy stoją na kratce drzwi.
const OBJECTS := [
	["house_red", Vector2i(17, 20)],  # chata mieszkańców
	["house_ochre", Vector2i(24, 20)],
	["shop", Vector2i(33, 20)],
	["house_stone", Vector2i(45, 20)],
	["house_wood", Vector2i(18, 28)],
	["well", Vector2i(31, 25)],
	["lantern", Vector2i(28, 20)],
	["lantern", Vector2i(26, 22)],
	["lantern", Vector2i(36, 22)],
	["signpost", Vector2i(21, 23)],
	["barrels", Vector2i(38, 20)],
	["hay_cart", Vector2i(41, 20)],
	["fence", Vector2i(41, 24)],
	["fence", Vector2i(44, 24)],
	["fence", Vector2i(47, 24)],
]
## Mieszkańcy na ulicy i rynku: [scena, kratka]; sklepikarz i mieszkanka stoją we wnętrzach (build_village_rooms.gd).
const NPCS := [
	["res://scenes/world/npcs/man.tscn", Vector2i(28, 23)],  # przy studni
	["res://scenes/world/npcs/child.tscn", Vector2i(44, 26)],  # przy płocie
	["res://scenes/world/npcs/hunter.tscn", Vector2i(49, 22)],  # przy wschodnim wyjściu
]
const COTTAGE_DOOR := Vector2i(17, 20)
const SHOP_DOOR := Vector2i(33, 20)
const START := Vector2i(2, 22)
const TREE_CHANCE := 0.3
const SHRUB_CHANCE := 0.04
const DECORATION_CHANCE := 0.07


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := VillageMapBuilder.new("Village", SIZE, SEED)
	map.add_walkway(STREET)
	map.add_walkway(PLAZA)
	map.add_walkway(LANE)
	map.add_stream(_stream_x, STREAM_WIDTH)
	map.paint_ground()
	map.carve_bridge(BRIDGE)
	map.add_bridge_sprite(BRIDGE_SCENE, BRIDGE)
	for entry: Array in OBJECTS:
		map.add_object(OBJ + (entry[0] as String) + ".tscn", entry[1])
	for npc: Array in NPCS:
		map.add_object(npc[0], npc[1])
	map.place_nature("bush_round", Vector2i(21, 20))  # zatyka wąską przerwę między chatą a domem
	map.forest_border()
	map.scatter_nature_trees(Rect2i(3, 3, SIZE.x - 6, SIZE.y - 6), TREE_CHANCE)
	map.seal_border()
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var west := map.edge_area(Vector2i.LEFT)
	var east := map.edge_area(Vector2i.RIGHT)
	map.add_exit("ExitHome", west, HOME_MAP, HOME_ARRIVAL, Vector2i.LEFT)
	map.add_exit("ExitPond", east, "", Vector2i.ZERO, Vector2i.DOWN, LOCKED_CHORES)
	map.add_exit("ExitCottage", Rect2i(COTTAGE_DOOR, Vector2i.ONE), COTTAGE_MAP, ROOM_ARRIVAL, Vector2i.UP)
	map.add_exit("ExitShop", Rect2i(SHOP_DOOR, Vector2i.ONE), SHOP_MAP, ROOM_ARRIVAL, Vector2i.UP)
	map.report_leaks(START, [west, east] as Array[Rect2i])
	print("Przybycie z domu: ", MapBuilder.arrival_cell(west, Vector2i.LEFT), " (obszar ", west, ")")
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
