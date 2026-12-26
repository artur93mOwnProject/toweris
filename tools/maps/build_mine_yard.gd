extends SceneTree
## Buduje plac przed sztolnią (scenes/world/mine_yard.tscn): ostatni przystanek za Kohaku. Korzeń Hanataki
## zamyka plac od północy, w nim wejście do sztolni bursztynu, zastawione po ataku potworów. Spod korzenia
## bije źródło: strumień płynie dalej przez miasteczko. Na placu Sztygar i górnicy bez pracy.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_mine_yard.gd [-- --force]

const SCENE_PATH := "res://scenes/world/mine_yard.tscn"
const WATER_MASK := "res://data/water/mine_yard_water.res"
const SIZE := Vector2i(40, 28)
const SEED := 61
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8

const KOHAKU := "res://scenes/world/kohaku.tscn"
const KOHAKU_ARRIVAL := Vector2i(42, 1)  ## pod północnym wyjściem z miasteczka (build_kohaku.gd)
const HOLLOW := "res://scenes/world/hollow.tscn"
const HOLLOW_ARRIVAL := Vector2i(32, 46)  ## tuż za wejściem (build_hollow.gd)
const LOCKED_HOLLOW := "res://data/dialogues/locked_hollow.tres"
const OPEN_FLAG := "quest_boar"  ## bramę otwiera Sztygar

const ROOT := [[Vector2(20, -2), Vector2(26, 9)], [Vector2(-1, 8), Vector2(5, 8)], [Vector2(41, 8), Vector2(5, 7)]]
## Oś korzenia dla malarza kory: łuk nad placem.
const ROOT_AXES := [[[Vector2(-6, 18), Vector2(-1, 8), Vector2(9, 1), Vector2(20, -1), Vector2(31, 1), Vector2(41, 8), Vector2(46, 18)], 12.0, 12.0]]
const FALL_PX := Vector2(186, 73)  ## lewy górny róg słupa wody (SPRINGS w paint_places.py)
const SPRING_AREA := Rect2i(8, 3, 6, 6)  ## bez krzaków i kwiatów na tle wodospadu
const MINE_COLUMN := 23
const MINE_ROWS := Vector2i(3, 12)
const STREAM_X := 11
const STREAM_BENDS := Vector2(2.0, 0.3)
const STREAM_WIDTH := 2
const PLAZA_CENTER := Vector2i(23, 14)
const PLAZA_RADIUS := Vector2i(8, 4)
const PATHS := [[Vector2i(23, 14), Vector2i(21, 19), Vector2i(20, 25), Vector2i(20, 34)]]
const PATH_WIDTH := 3.0
const WOODS := [
	[Vector2(3, 20), Vector2(4, 5)], [Vector2(6, 27), Vector2(4, 3)], [Vector2(37, 19), Vector2(3, 5)],
	[Vector2(34, 27), Vector2(6, 3)],
]
const VILLAGE := "res://scenes/world/objects/village/"
const MINE := "res://scenes/world/objects/mine/"
const GATE := MINE + "mine_entrance_site.tscn"
const BARRICADE := MINE + "barricade.tscn"  ## znika, gdy Sztygar otworzy bramę
## [scena, kratka]
const OBJECTS := [
	[MINE + "ore_cart", Vector2i(28, 12)],
	[MINE + "amber_crates", Vector2i(30, 14)],
	[MINE + "drying_rack", Vector2i(17, 12)],
	[MINE + "tool_rack", Vector2i(31, 17)],
	[MINE + "campfire", Vector2i(26, 18)],
	[VILLAGE + "bench", Vector2i(28, 20)],
	[VILLAGE + "lantern", Vector2i(19, 13)],
	[VILLAGE + "lantern", Vector2i(18, 21)],
	[VILLAGE + "barrels", Vector2i(16, 16)],
]
const FREED := "old_boar_defeated"  ## od tej flagi górnicy wracają do pracy
## Mieszkańcy: [scena, przystanki, spojrzenia, od flagi, do flagi].
const PEOPLE := [
	["foreman", [Vector2i(25, 11)], [Vector2i.DOWN], "", ""],
	["miner_man", [Vector2i(24, 18)], [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN], "", FREED],
	["miner_woman", [Vector2i(29, 18)], [Vector2i.LEFT, Vector2i.LEFT, Vector2i.UP], "", FREED],
	["miner_man", [Vector2i(22, 12), Vector2i(29, 15)], [Vector2i.UP, Vector2i.RIGHT], FREED, ""],
	["miner_woman", [Vector2i(27, 13), Vector2i(20, 14), Vector2i(24, 17)], [Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN], FREED, ""],
]
const SHRUB_CHANCE := 0.04
const DECORATION_CHANCE := 0.12


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("MineYard", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_terrain("root", map.blobs(ROOT, noise))
	var mine := Vector2i(MINE_COLUMN, map.terrain_foot("root", MINE_COLUMN, MINE_ROWS))
	map.add_walkway(Rect2i(mine + Vector2i.DOWN, Vector2i(2, PLAZA_CENTER.y - mine.y)))
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.add_plaza(PLAZA_CENTER, PLAZA_RADIUS)
	map.settle_paths()
	map.add_stream(_stream_x, _stream_width)
	map.paint_ground()
	PlacePainting.dress(map, "mine_yard", ROOT_AXES)
	PlacePainting.add_spring(map, "mine_yard", WATER_MASK, FALL_PX)
	map.reserve(SPRING_AREA)
	map.open_cell(mine)
	map.keep_in_view(map.add_object(GATE, mine).covered_cells())
	map.add_bridge_sprite_at(BARRICADE, mine)
	for entry: Array in OBJECTS:
		map.keep_in_view(map.add_object((entry[0] as String) + ".tscn", entry[1]).covered_cells())
	for person: Array in PEOPLE:
		map.add_person(person)
	var south := map.edge_area(Vector2i.DOWN)
	var start := MapBuilder.arrival_cell(south, Vector2i.DOWN)
	map.add_exit("ExitKohaku", south, KOHAKU, KOHAKU_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitHollow", Rect2i(mine, Vector2i.ONE), HOLLOW, HOLLOW_ARRIVAL, Vector2i.UP, LOCKED_HOLLOW, OPEN_FLAG)
	map.plant_south_edge()
	map.fill_thicket(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	map.report_leaks(start, [south] as Array[Rect2i])
	print("Sztolnia: ", mine, "; przybycie z Kohaku: ", start, "; wyjście: ", south)
	map.add_ambience(true)
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


func _stream_x(y: int) -> int:
	return STREAM_X + roundi(STREAM_BENDS.x * sin(y * STREAM_BENDS.y))


## Strumień zaczyna się pod korzeniem (wyżej przykrywa go kora).
func _stream_width(_y: int) -> int:
	return STREAM_WIDTH
