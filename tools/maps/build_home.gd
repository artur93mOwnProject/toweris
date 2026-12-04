extends SceneTree
## Buduje mapę „dom bohatera i okolica” (pierwszy ekran gry): polana w lasku,
## miejsce pod dom i trzy ścieżki do wyjść: do lasu (północ), na skałki (zachód), do wioski (wschód).
## Przejścia: drzwi domu otwarte; do lasu dopiero po rozmowie z mamą (flaga quest_firewood);
## na skałki i do wioski zamknięte (najpierw drewno dla mamy).
## Narracja jest w intro (scenes/intro/intro.tscn), które przenosi bohatera tutaj.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_home.gd [-- --force]

const SCENE_PATH := "res://scenes/world/home.tscn"
const SIZE := Vector2i(36, 24)
const HOUSE_LOT := Rect2i(14, 5, 9, 8)  # działka domu z podwórkiem: bez drzew i kwiatków
const HOUSE_SCENE := "res://scenes/world/objects/hero_house.tscn"
const HOUSE_DOOR := Vector2i(17, 12)
const WOODPILE_SCENE := "res://scenes/world/objects/woodpile.tscn"
const WOODPILE := Vector2i(20, 12)  # przy prawej ścianie domu (2 kratki w górę)
const CHOPPING_LOG_SCENE := "res://scenes/world/objects/chopping_log.tscn"
const CHOPPING_LOG := Vector2i(21, 13)  # przed stosem drewna; wbita siekiera (samouczek ekwipunku)
const HERO_START := Vector2i(17, 13)  # przed drzwiami domu (zwykle bohater przychodzi z pokoju)

const FOREST_MAP := "res://scenes/world/forest_1.tscn"
const FOREST_ARRIVAL := Vector2i(21, 22)  # dół ścieżki w lesie
const LOCKED_CHORES := "res://data/dialogues/locked_chores.tres"
const LOCKED_SEE_MOM := "res://data/dialogues/locked_see_mom.tres"
const QUEST_FIREWOOD := "quest_firewood"  # mama zleciła drewno: las się otwiera
const HOUSE_MAP := "res://scenes/world/house_ground.tscn"
const HOUSE_ARRIVAL := Vector2i(6, 10)  # na parterze tuż za drzwiami

## Kręte ścieżki przez punkty kontrolne (punkty poza mapą = wyjście za krawędź).
const PATHS := [
	[Vector2i(17, 13), Vector2i(17, 16), Vector2i(12, 18), Vector2i(7, 15), Vector2i(3, 11), Vector2i(-2, 10)],  # na skałki (zachód)
	[Vector2i(17, 16), Vector2i(23, 18), Vector2i(30, 16), Vector2i(37, 17)],  # do wioski (wschód)
	[Vector2i(25, 17), Vector2i(28, 11), Vector2i(25, 5), Vector2i(26, -2)],  # do lasu (północ)
]
const PATH_WIDTH := 3.0
const TREE_CHANCE := 0.45
const DECOR_CHANCE := 0.08


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := MapBuilder.new("Home", SIZE, 7)
	map.fill_grass()
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.paint_paths()
	map.reserve(HOUSE_LOT)
	map.add_object(HOUSE_SCENE, HOUSE_DOOR)
	map.add_object(WOODPILE_SCENE, WOODPILE)
	map.add_object(CHOPPING_LOG_SCENE, CHOPPING_LOG)
	map.tree_border()
	map.scatter_trees(Rect2i(2, 2, SIZE.x - 4, SIZE.y - 4), TREE_CHANCE, 1)
	map.scatter_decor(DECOR_CHANCE)
	_add_exits(map)
	map.add_hero(HERO_START)
	map.save(SCENE_PATH)
	quit()


func _add_exits(map: MapBuilder) -> void:
	var north := map.edge_area(Vector2i.UP)
	map.add_exit("ExitForest", north, FOREST_MAP, FOREST_ARRIVAL, Vector2i.UP, LOCKED_SEE_MOM, QUEST_FIREWOOD)
	map.add_exit("ExitRocks", map.edge_area(Vector2i.LEFT), "", Vector2i.ZERO, Vector2i.DOWN, LOCKED_CHORES)
	map.add_exit("ExitVillage", map.edge_area(Vector2i.RIGHT), "", Vector2i.ZERO, Vector2i.DOWN, LOCKED_CHORES)
	map.add_exit("ExitDoor", Rect2i(HOUSE_DOOR, Vector2i.ONE), HOUSE_MAP, HOUSE_ARRIVAL, Vector2i.UP)
	# Las wraca tutaj: tę kratkę wpisz w ExitHome w forest_1.tscn (spawn_cell).
	print("Przybycie z lasu: ", MapBuilder.arrival_cell(north, Vector2i.UP), " (obszar ", north, ")")
