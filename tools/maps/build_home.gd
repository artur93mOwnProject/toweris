extends SceneTree
## Buduje mapę „dom bohatera i okolica” (pierwszy ekran gry) w nowym stylu: polana w lasku,
## miejsce pod dom i trzy ścieżki do wyjść: do lasu (północ), na skałki (zachód), do wioski (wschód).
## Przejścia: drzwi domu otwarte; do lasu dopiero po rozmowie z mamą (flaga quest_firewood);
## na skałki i do wioski dopiero po prologu (flaga prologue_done).
## Narracja jest w intro (scenes/intro/intro.tscn), które przenosi bohatera tutaj.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_home.gd [-- --force]

const SCENE_PATH := "res://scenes/world/home.tscn"
const SIZE := Vector2i(36, 24)
const HOUSE_LOT := Rect2i(11, 9, 14, 7)  # podwórko przed domem: bez drzew, krzaków i kwiatków (za domem może rosnąć las)
const HOUSE_AROUND := Rect2i(12, 3, 11, 7)  # przejście za domem i po bokach: bez drzew i krzaków
const HOUSE_SCENE := "res://scenes/world/objects/hero_house.tscn"
const HOUSE_DOOR := Vector2i(17, 12)
const WOODPILE_SCENE := "res://scenes/world/objects/woodpile.tscn"
const WOODPILE := Vector2i(22, 12)  # przy prawej ścianie domu (2 kratki szerokości)
const CHOPPING_LOG_SCENE := "res://scenes/world/objects/chopping_log.tscn"
const CHOPPING_LOG := Vector2i(22, 14)  # przed stosem drewna; wbita siekiera (samouczek ekwipunku)
const HERO_START := Vector2i(17, 13)  # przed drzwiami domu (zwykle bohater przychodzi z pokoju)

const FOREST_MAP := "res://scenes/world/forest_1.tscn"
const FOREST_ARRIVAL := Vector2i(21, 24)  # dół ścieżki w lesie (build_forest.gd wypisuje tę kratkę)
const LOCKED_CHORES := "res://data/dialogues/locked_chores.tres"
const LOCKED_SEE_MOM := "res://data/dialogues/locked_see_mom.tres"
const QUEST_FIREWOOD := "quest_firewood"  # mama zleciła drewno: las się otwiera
const VILLAGE_MAP := "res://scenes/world/village.tscn"
const VILLAGE_ARRIVAL := Vector2i(1, 27)  # zachodni brzeg wioski (build_village.gd wypisuje tę kratkę)
const QUEST_PROLOGUE := "prologue_done"  # po prologu wioska i skałki się otwierają
const ROCKS_MAP := "res://scenes/world/rocks.tscn"
const ROCKS_ARRIVAL := Vector2i(34, 14)  # wschodni brzeg skałek (build_rocks.gd wypisuje tę kratkę)
const HOUSE_MAP := "res://scenes/world/house_ground.tscn"
const HOUSE_ARRIVAL := Vector2i(7, 14)  # na parterze tuż za drzwiami (build_house_ground.gd)

## Dróżka spod drzwi: 2 wierzchołki szerokości, więc jest wyśrodkowana na kolumnie drzwi.
const DOOR_WALKWAY := Rect2i(17, 13, 2, 4)
## Kręte ścieżki przez punkty kontrolne w wierzchołkach siatki (punkty poza mapą = wyjście za krawędź).
const PATHS := [
	[Vector2i(18, 16), Vector2i(12, 18), Vector2i(7, 15), Vector2i(3, 11), Vector2i(-2, 10)],  # na skałki (zachód)
	[Vector2i(18, 16), Vector2i(23, 18), Vector2i(30, 16), Vector2i(37, 17)],  # do wioski (wschód)
	[Vector2i(25, 17), Vector2i(28, 11), Vector2i(26, 5), Vector2i(26, -2)],  # do lasu (północ)
]
const PATH_WIDTH := 3.0
const TREE_CHANCE := 0.85
const SHRUB_CHANCE := 0.04
const DECORATION_CHANCE := 0.06


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := WangMapBuilder.new("Home", SIZE, 7)
	map.add_walkway(DOOR_WALKWAY)
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.paint_ground()
	map.reserve(HOUSE_LOT)
	map.reserve(HOUSE_AROUND)
	map.add_object(HOUSE_SCENE, HOUSE_DOOR)
	map.add_object(WOODPILE_SCENE, WOODPILE)
	map.add_object(CHOPPING_LOG_SCENE, CHOPPING_LOG)
	map.forest_border()
	map.scatter_nature_trees(Rect2i(3, 3, SIZE.x - 6, SIZE.y - 6), TREE_CHANCE)
	map.seal_border()
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var edge_exits := _add_exits(map)
	map.report_leaks(HERO_START, edge_exits)
	map.add_ambience()
	map.add_hero(HERO_START)
	map.save(SCENE_PATH)
	quit()


## Dodaje przejścia; zwraca obszary przejść na brzegu mapy (do sprawdzenia dziur w brzegu).
func _add_exits(map: WangMapBuilder) -> Array[Rect2i]:
	var north := map.edge_area(Vector2i.UP)
	var west := map.edge_area(Vector2i.LEFT)
	var east := map.edge_area(Vector2i.RIGHT)
	map.add_exit("ExitForest", north, FOREST_MAP, FOREST_ARRIVAL, Vector2i.UP, LOCKED_SEE_MOM, QUEST_FIREWOOD)
	map.add_exit("ExitRocks", west, ROCKS_MAP, ROCKS_ARRIVAL, Vector2i.LEFT, LOCKED_CHORES, QUEST_PROLOGUE)
	map.add_exit("ExitVillage", east, VILLAGE_MAP, VILLAGE_ARRIVAL, Vector2i.RIGHT, LOCKED_CHORES, QUEST_PROLOGUE)
	map.add_exit("ExitDoor", Rect2i(HOUSE_DOOR, Vector2i.ONE), HOUSE_MAP, HOUSE_ARRIVAL, Vector2i.UP)
	# Las wraca tutaj: tę kratkę wpisz w ExitHome w forest_1.tscn (spawn_cell).
	print("Przybycie z lasu: ", MapBuilder.arrival_cell(north, Vector2i.UP), " (obszar ", north, ")")
	return [north, west, east]
