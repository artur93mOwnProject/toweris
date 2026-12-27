extends SceneTree
## Buduje słoneczne ruiny (scenes/world/ruins.tscn), nieobowiązkową polanę na mapie świata między Erabarą a Kohaku:
## soczewka łapie słońce, a cztery bursztynowe lustra prowadzą promień do jednej z dwóch wnęk w skale, zamkniętych
## korzeniami. Uczy luster przed sercem korzenia (build_hollow_3.gd). Wyjście: wschód = mapa świata.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_ruins.gd [-- --force], potem
## python3 tools/art/paint_places.py ruins, --import i jeszcze raz generator (PlacePainting).

const SCENE_PATH := "res://scenes/world/ruins.tscn"
const SIZE := Vector2i(34, 26)
const SEED := 83
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const OBJ := "res://scenes/world/objects/"
const WORLD_MAP := "res://scenes/world/world.tscn"
const WORLD_ARRIVAL := Vector2i(62, 80)  # przed ruinami na mapie świata (RUINS_DOOR w build_world.gd)

const LENS := Vector2i(4, 18)
const WEST := 8  ## kolumna zachodniej wnęki
const MIDDLE := 16
const EAST := 24  ## kolumna wschodniej wnęki
const LOW_ROW := 18  ## tędy biegnie promień z soczewki
const HIGH_ROW := 12  ## a tędy do obu wnęk
const GATE_ROW := 8
const MIRRORS := [  # [nazwa, kratka, czy na początku stoi jak „/”]
	["MirrorStart", Vector2i(MIDDLE, LOW_ROW), false], ["MirrorMiddle", Vector2i(MIDDLE, HIGH_ROW), false],
	["MirrorWest", Vector2i(WEST, HIGH_ROW), true], ["MirrorEast", Vector2i(EAST, HIGH_ROW), false],
]
## Góry: na północy ściana z wnękami, na południu próg, na którym gaśnie promień puszczony w dół.
const HILLS := [
	[[Vector2(17, 1), Vector2(24, 7)], [Vector2(-1, 8), Vector2(4, 8)], [Vector2(17, 25), Vector2(15, 3.2)]],
	[[Vector2(16, -1), Vector2(6, 5)], [Vector2(32, -1), Vector2(5, 5)], [Vector2(0, 0), Vector2(5, 6)]],
]
## Wolne wnęki z dojściem i cała polana, na której biegną promienie.
const CLEAR: Array[Rect2i] = [
	Rect2i(WEST - 1, 4, 3, 7), Rect2i(EAST - 1, 6, 3, 5), Rect2i(EAST - 2, 4, 5, 2), Rect2i(3, 10, 30, 10),
]
const PLAZA_CENTER := Vector2i(16, 15)
const PLAZA_RADIUS := Vector2i(6, 4)
const PATHS := [[Vector2i(16, 15), Vector2i(26, 16), Vector2i(36, 16)]]
const PATH_WIDTH := 3.0
const PROPS := [
	["world/climbing_rock", Vector2i(10, 15)], ["world/climbing_rock", Vector2i(21, 15)],
	["world/climbing_rock", Vector2i(12, 20)], ["world/climbing_rock", Vector2i(20, 20)],
	["world/boulder", Vector2i(5, 14)], ["world/boulder", Vector2i(28, 13)],
]
const WOODS := [[Vector2(1, 23), Vector2(3, 4)], [Vector2(33, 25), Vector2(3, 2.5)], [Vector2(33, 9), Vector2(2.5, 2.5)]]
const SHRUB_CHANCE := 0.04
const DECORATION_CHANCE := 0.09


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Ruins", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.add_plaza(PLAZA_CENTER, PLAZA_RADIUS)
	map.settle_paths()
	for area in CLEAR:
		map.keep_clear(area)
	map.add_hills(map.tiers(HILLS, noise))
	map.paint_ground()
	_add_puzzle(map)
	for prop: Array in PROPS:
		map.add_object(OBJ + (prop[0] as String) + ".tscn", prop[1])  # część słupów stoi na udeptanej ziemi
	map.fill_woods(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.hang_vines(0.25)
	PlacePainting.dress(map, "ruins")
	map.plant_shelves(0.2)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var east := map.edge_area(Vector2i.RIGHT)
	map.add_exit("ExitWorld", east, WORLD_MAP, WORLD_ARRIVAL, Vector2i.DOWN)
	var start := MapBuilder.arrival_cell(east, Vector2i.RIGHT)
	map.report_leaks(start, [east] as Array[Rect2i])
	print("Przybycie z mapy świata: ", start, " (obszar ", east, ")")
	map.add_puzzle_views(false)
	map.add_ambience()
	map.add_intro("res://data/dialogues/ruins_intro.tres", "ruins_seen")
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


func _add_puzzle(map: HillMapBuilder) -> void:
	map.add_checked(OBJ + "ruins/sun_lens.tscn", LENS)
	for mirror: Array in MIRRORS:
		_place(map, "hollow/amber_mirror", mirror[0], mirror[1],
				{"flag": "ruins_" + (mirror[0] as String).to_snake_case(), "starts_slash": mirror[2]})
	for column: int in [WEST, EAST]:
		var side := "West" if column == WEST else "East"
		_place(map, "hollow/root_gate", "Roots" + side, Vector2i(column - 1, GATE_ROW), {"footprint": Rect2i(0, 0, 3, 1)})
		map.reserve(Rect2i(column - 1, 4, 3, HIGH_ROW - 3))
		_place(map, "ruins/ruins_chest", "Chest" + side, Vector2i(column, 4) if column == WEST else Vector2i(column - 1, 4),
				{"talk": load("res://data/talks/ruins_chest_%s.tres" % side.to_lower())})
	map.add_object(OBJ + "ruins/ruins_carving.tscn", Vector2i(EAST + 1, 4))
	map.reserve(Rect2i(LENS.x, LOW_ROW, MIDDLE - LENS.x, 1))
	map.reserve(Rect2i(WEST, HIGH_ROW, EAST - WEST, 1))


func _place(map: HillMapBuilder, scene: String, node_name: String, c: Vector2i, values: Dictionary) -> void:
	var node := map.add_object(OBJ + scene + ".tscn", c)
	node.name = node_name
	for key: String in values:
		node.set(key, values[key])
