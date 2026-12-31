extends SceneTree
## Buduje obóz kandydatów (scenes/world/camp.tscn) po drugiej stronie korzenia, na drodze z Kohaku do stolicy: z bramy
## w korzeniu wychodzi się na polanę z ogniskiem i namiotami, a droga wiedzie dalej na wschód (na razie koniec dema).
## Pierwszego dnia jest wieczór (EveningLight); po nocy przy ognisku postacie stoją gdzie indziej, a brodatego kandydata już nie ma.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_camp.gd [-- --force], potem
## python3 tools/art/paint_places.py camp, --import i jeszcze raz generator (PlacePainting).

const SCENE_PATH := "res://scenes/world/camp.tscn"
const SIZE := Vector2i(40, 28)
const SEED := 61
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const OBJ := "res://scenes/world/objects/"
const GLOW := OBJ + "hollow/lantern_glow.tscn"
const PASSAGE := "res://scenes/world/passage.tscn"
const PASSAGE_ARRIVAL := Vector2i(27, 22)  ## przy prawym wylocie tunelu (build_passage.gd wypisuje tę kratkę)
const WAKABA := "res://scenes/world/wakaba.tscn"
const WAKABA_ARRIVAL := Vector2i(1, 25)  ## przy zachodnim brzegu stolicy (build_wakaba.gd wypisuje tę kratkę)
const LOCKED_ROAD := "res://data/dialogues/locked_camp_road.tres"
const ROAD_FLAG := "red_petal_seen"
const EVENING_SCRIPT := "res://scripts/world/evening_light.gd"
const NIGHT := "camp_night"

const GATE_COLUMN := 9
const GATE_ROWS := Vector2i(4, 14)  ## w tych rzędach leży stopa ściany korzenia z bramą
## Korzeń: [środek, półosie].
const ROOT := [[Vector2(8, 0), Vector2(14, 8)], [Vector2(24, -2), Vector2(12, 6)], [Vector2(-1, 10), Vector2(3.4, 9)]]
const ROOT_AXES := [[[Vector2(48, -8), Vector2(34, -3), Vector2(20, 1), Vector2(8, 3), Vector2(-4, 9), Vector2(-10, 18)], 12.0, 9.0]]
const PATHS := [
	[Vector2i(11, 14), Vector2i(16, 16), Vector2i(24, 17), Vector2i(31, 15), Vector2i(42, 16)],
]
const PATH_WIDTH := 3.0
const PLAZA_CENTER := Vector2i(19, 16)
const PLAZA_RADIUS := Vector2i(8, 4)
const WOODS := [
	[Vector2(3, 24), Vector2(6, 5)], [Vector2(14, 27), Vector2(7, 2.6)], [Vector2(27, 27), Vector2(8, 3)], [Vector2(37, 24), Vector2(5, 5)],
	[Vector2(38, 6), Vector2(4, 5)], [Vector2(31, 5), Vector2(4, 2.4)], [Vector2(3, 17), Vector2(2.4, 3)],
]
const FIRE := Vector2i(19, 15)
const LAMP := Vector2i(14, 12)
const OBJECTS := [
	["camp/camp_fire", FIRE],
	["camp/bearded_tent", Vector2i(12, 21)],  # brodaty kandydat umiera tu w nocy
	["camp/tent_blue", Vector2i(23, 10)],
	["camp/tent_sand", Vector2i(28, 21)],
	["camp/red_petal", Vector2i(15, 21)],
	["village/lantern_right", LAMP],
	["village/bench", Vector2i(18, 11)],
	["village/barrels", Vector2i(27, 10)],
	["village/hay_cart", Vector2i(21, 21)],
	["camp/road_sign", Vector2i(35, 13)],  # po nocy przejmuje cel na mapie: tędy do stolicy
]
## Kandydaci: [scena, przystanki, spojrzenia, od flagi, do flagi].
const PEOPLE := [
	["camp_hooded", [Vector2i(25, 15)], [Vector2i.LEFT, Vector2i.LEFT, Vector2i.DOWN], "", NIGHT],
	["camper_bearded", [Vector2i(16, 15)], [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN], "", NIGHT],
	["camper_archer", [Vector2i(21, 13)], [Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP], "", NIGHT],
	["camper_miner", [Vector2i(19, 18)], [Vector2i.UP], "", NIGHT],
	["camp_hooded", [Vector2i(17, 19)], [Vector2i.LEFT], NIGHT, ""],
	["camper_archer", [Vector2i(28, 14)], [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT], NIGHT, ""],
	["camper_miner", [Vector2i(23, 13)], [Vector2i.LEFT, Vector2i.DOWN], NIGHT, ""],
]
const SHRUB_CHANCE := 0.04
const DECORATION_CHANCE := 0.1


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Camp", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_terrain("root", map.blobs(ROOT, noise))
	var gate := Vector2i(GATE_COLUMN, map.terrain_foot("root", GATE_COLUMN, GATE_ROWS))
	_add_roads(map, gate)
	map.paint_ground()
	PlacePainting.dress(map, "camp", ROOT_AXES)
	map.open_cell(gate)
	_add_objects(map, gate)
	var east := map.edge_area(Vector2i.RIGHT)
	var back := MapBuilder.arrival_cell(east, Vector2i.RIGHT)
	map.add_exit("ExitPassage", Rect2i(gate, Vector2i.ONE), PASSAGE, PASSAGE_ARRIVAL, Vector2i.UP)
	map.add_exit("ExitCapital", east, WAKABA, WAKABA_ARRIVAL, Vector2i.RIGHT, LOCKED_ROAD, ROAD_FLAG)
	map.plant_south_edge()
	map.fill_thicket(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var start := gate + Vector2i.DOWN
	map.report_leaks(start, [east] as Array[Rect2i])
	print("Brama: ", gate, "; przybycie spod korzenia: ", start, "; droga do stolicy: ", back)
	map.add_ambience(true)
	_add_evening(map.root)
	map.add_intro("res://data/dialogues/camp_arrival.tres", "camp_reached")
	map.add_intro("res://data/dialogues/camp_morning.tres", "camp_morning_seen", NIGHT)
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


func _add_roads(map: HillMapBuilder, gate: Vector2i) -> void:
	var from_gate: Array[Vector2i] = [gate + Vector2i(1, 2), Vector2i(11, 14)]
	map.add_path(from_gate, PATH_WIDTH)
	map.add_walkway(Rect2i(gate + Vector2i.DOWN, Vector2i(2, 3)))
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.add_plaza(PLAZA_CENTER, PLAZA_RADIUS)
	map.settle_paths()


func _add_objects(map: HillMapBuilder, gate: Vector2i) -> void:
	map.keep_in_view(map.add_object(OBJ + "world/root_gate_site.tscn", gate).covered_cells())
	map.keep_in_view([gate, gate + Vector2i.DOWN, gate + Vector2i.DOWN * 2] as Array[Vector2i])
	for entry: Array in OBJECTS:
		var cell: Vector2i = entry[1]
		var object := map.add_object(OBJ + (entry[0] as String) + ".tscn", cell)
		map.keep_in_view(object.covered_cells())
		map.keep_in_view([cell, cell + Vector2i.DOWN] as Array[Vector2i])
	for cell: Vector2i in [FIRE, LAMP]:
		map.add_bridge_sprite_at(GLOW, cell)
	for person: Array in PEOPLE:
		map.add_person(person)


func _add_evening(root: Node2D) -> void:
	var evening := Node.new()
	evening.name = "EveningLight"
	evening.set_script(load(EVENING_SCRIPT))
	evening.set("until_flag", NIGHT)
	root.add_child(evening)
	evening.owner = root
