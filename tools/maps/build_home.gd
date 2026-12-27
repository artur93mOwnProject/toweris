extends SceneTree
## Buduje mapę „dom bohatera i okolica” (pierwszy ekran gry): dom na polanie między piętrowymi wzgórzami, oczko wodne
## w rogu mapy, podwórko i las o nierównym brzegu. Trzy ścieżki: do lasu (północ), na skałki (zachód), do wioski (wschód).
## Pierwszy kadr pokazuje kratki ok. 3–32 × 5–21, dlatego góry i woda sięgają w głąb mapy.
## Przejścia: drzwi domu otwarte; do lasu dopiero po rozmowie z mamą (flaga quest_firewood);
## na skałki i do wioski dopiero po prologu (flaga prologue_done).
## Narracja jest w intro (scenes/intro/intro.tscn), które przenosi bohatera tutaj.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_home.gd [-- --force]

const SCENE_PATH := "res://scenes/world/home.tscn"
const SIZE := Vector2i(36, 24)
const SEED := 7
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const WATER_MASK := "res://data/water/home_water.res"
const HOUSE_AREA := Rect2i(12, 5, 11, 9)  # dom z przejściem dookoła: bez gór i wody
const HOUSE_BACK := Rect2i(14, 3, 7, 3)  # za domem bez kwiatków: wyglądałyby, jakby rosły na dachu
const LOG_AREA := Rect2i(20, 13, 5, 3)  # dojście do pieńka z siekierą: bez krzaków
const HOUSE_SCENE := "res://scenes/world/objects/hero_house.tscn"
const HOUSE_DOOR := Vector2i(17, 12)
const WOODPILE_SCENE := "res://scenes/world/objects/woodpile.tscn"
const WOODPILE := Vector2i(22, 12)  # przy prawej ścianie domu (2 kratki szerokości)
const CHOPPING_LOG_SCENE := "res://scenes/world/objects/chopping_log.tscn"
const CHOPPING_LOG := Vector2i(22, 14)  # przed stosem drewna; wbita siekiera (samouczek ekwipunku)
const POND_WASH_SCENE := "res://scenes/world/objects/pond_wash.tscn"
const POND_WASH := Vector2i(9, 18)  # woda przy brzegu: tu bohater zmywa śluz po prologu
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
	[Vector2i(18, 16), Vector2i(12, 17), Vector2i(7, 14), Vector2i(3, 11), Vector2i(-2, 10)],  # na skałki (zachód)
	[Vector2i(18, 16), Vector2i(23, 18), Vector2i(30, 16), Vector2i(37, 17)],  # do wioski (wschód)
	[Vector2i(25, 17), Vector2i(29, 11), Vector2i(26, 5), Vector2i(26, -2)],  # do lasu (północ)
]
const PATH_WIDTH := 3.0
## Kępy terenu: [środek, półosie]
const WATER := [[Vector2(6.5, 20.5), Vector2(4.6, 3)], [Vector2(6, 25), Vector2(5, 4)], [Vector2(-1, 21), Vector2(6, 1.6)]]
## Piętra gór od najniższego, każde z kęp jak wyżej
const HILLS := [
	[[Vector2(4, 0), Vector2(8, 6)], [Vector2(8, 3), Vector2(4, 3)], [Vector2(17, -4), Vector2(9, 4.5)], [Vector2(35, 1), Vector2(5, 5)]],
	[[Vector2(3, -2), Vector2(6, 5)], [Vector2(36, -2), Vector2(4, 4)]],
]
const WOODS := [
	[Vector2(0, 15), Vector2(3, 2.5)], [Vector2(20, 23), Vector2(3, 3)], [Vector2(22, 25), Vector2(6, 2.6)],
	[Vector2(31, 22), Vector2(4.5, 4)], [Vector2(35, 11), Vector2(3, 3)], [Vector2(18, 25), Vector2(22, 2.4)],
]
const VINES := 0.2  ## szansa na pnącze na kratce ściany
const PLANTS := 0.2  ## szansa na roślinę na kratce półki
const SHRUB_CHANCE := 0.04
const DECORATION_CHANCE := 0.1
const VILLAGE_DIR := "res://scenes/world/objects/village/"
const YARD := {  ## podwórko: scena -> kratka
	"swing_oak": Vector2i(10, 12), "garden_plot": Vector2i(24, 10), "bench": Vector2i(14, 19),
}


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Home", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_walkway(DOOR_WALKWAY)
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.settle_paths()
	map.keep_clear(HOUSE_AREA)
	map.add_terrain("sea", map.blobs(WATER, noise))
	map.add_hills(map.tiers(HILLS, noise))
	map.paint_ground()
	map.add_living_water(WATER_MASK)
	map.add_object(HOUSE_SCENE, HOUSE_DOOR)  # próg domu leży na dróżce, więc bez add_checked
	map.add_checked(WOODPILE_SCENE, WOODPILE)
	map.add_checked(CHOPPING_LOG_SCENE, CHOPPING_LOG)
	for scene: String in YARD:
		map.add_checked(VILLAGE_DIR + scene + ".tscn", YARD[scene])
	map.add_object(POND_WASH_SCENE, POND_WASH)  # stoi w wodzie, więc bez pytania o wolną kratkę
	map.reserve(LOG_AREA)
	map.reserve(Rect2i(POND_WASH + Vector2i.UP, Vector2i.ONE))
	map.reserve(HOUSE_BACK)
	map.plant_south_edge()
	map.fill_woods(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.hang_vines(VINES)
	PlacePainting.dress(map, "home")
	map.plant_shelves(PLANTS)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var edge_exits := _add_exits(map)
	map.report_leaks(HERO_START, edge_exits)
	map.add_ambience(true)
	map.add_hero(HERO_START)
	map.save(SCENE_PATH)
	quit()


## Dodaje przejścia; zwraca obszary przejść na brzegu mapy (do sprawdzenia dziur w brzegu).
func _add_exits(map: HillMapBuilder) -> Array[Rect2i]:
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
