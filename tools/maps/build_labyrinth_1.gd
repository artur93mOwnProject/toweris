extends SceneTree
## Buduje labyrinth_1 (scenes/world/labyrinth_1.tscn), pierwszą mapę labiryntu w korzeniach: uczy po kolei trzech rzeczy,
## które da się zrobić tylko we dwóch: płyty na zmianę, szczelina dla Asebiego, igła i światło.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_labyrinth_1.gd [-- --force],
## potem tools/art/paint_labyrinth.py, --import i jeszcze raz generator.

const NAME := "labyrinth_1"
const SIZE := Vector2i(60, 58)
const SEED := 71
const ARENA := "res://scenes/world/arena.tscn"
const ARENA_ARRIVAL := Vector2i(22, 8)  ## pod bramą w korzeniach areny (build_arena.gd)
const NEXT_MAP := "res://scenes/world/labyrinth_2.tscn"
const NEXT_ARRIVAL := Vector2i(46, 70)  ## wypisuje build_labyrinth_2.gd

const START := Vector2i(17, 48)
const FIRST := Vector2i(17, 30)
const NICHE := Vector2i(13, 18)
const HALL := Vector2i(43, 30)
const TOP := Vector2i(43, 10)
const ROOMS := [
	[Vector2(START), Vector2(11, 7)], [Vector2(FIRST), Vector2(11, 7)], [Vector2(NICHE), Vector2(5, 2.8)],
	[Vector2(HALL), Vector2(12, 7)], [Vector2(TOP), Vector2(12, 6.5)],
]
const TUNNELS := [
	[START, Vector2i(17, 61)], [START, FIRST], [FIRST, HALL], [HALL, TOP], [TOP, Vector2i(43, -4)],
	[HALL, Vector2i(43, 48), START],
]
const BRIDGE := Rect2i(42, 19, 2, 3)
const CAMP := Vector2i(10, 47)
## [scena, nazwa, kratka, towarzysze].
const MONSTERS := [
	["glow_moth", "MothHall", Vector2i(50, 32), []],
	["beetle", "BeetleTop", Vector2i(35, 10), []],
]


func _initialize() -> void:
	if FileAccess.file_exists("res://scenes/world/%s.tscn" % NAME) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % NAME)
		quit(1)
		return
	var map := LabyrinthLevel.new("Labyrinth1", SIZE, SEED, ROOMS, TUNNELS)
	var arrival := map.add_way_back("ExitArena", ARENA, ARENA_ARRIVAL, true)
	var from_next := map.add_way_on("ExitOn", Vector2i.UP, NEXT_MAP, NEXT_ARRIVAL)

	map.add_plate_gate("RootsFirst", Vector2i(17, 39), Vector2i.RIGHT, "maze1_first")
	map.add_plate("PlateSouth", Vector2i(12, 44), "maze1_first", "maze1_wait_south", Vector2i(15, 39))
	map.add_plate("PlateNorth", Vector2i(20, 34), "maze1_first", "maze1_wait_north", Vector2i(18, 39))

	var crack := map.add_crevice("Crevice", Vector2i(12, 28), Vector2i(14, 18), "maze1_spring")
	map.add_sap("SapHall", Vector2i(29, 30), Vector2i(31, 30), "maze1_spring", false)
	map.add_vein("CreviceVein", crack, Vector2i(28, 30), {"lit_flag": "maze1_spring"})

	map.add_river("SeedRiver", Vector2i(43, 19), Vector2i(43, 21), BRIDGE, "maze1_seed")
	var bank: Array[Vector2i] = [Vector2i(41, 22), Vector2i(42, 22), Vector2i(43, 22), Vector2i(44, 22)]
	map.add_seed("SeedPod", Vector2i(43, 22), bank, Vector2i.UP, LabyrinthLevel.middle_of(BRIDGE), "maze1_seed")
	map.add_flower("LightFlower", Vector2i(37, 26), "maze1_flower")

	map.add_shut_roots("RootsShortcut", Vector2i(31, 48), Vector2i.DOWN, "maze1_shortcut")
	map.place("labyrinth/root_lever", "ShortcutLever", Vector2i(34, 47), {"flag": "maze1_shortcut"})
	map.add_vein("ShortcutVein", Vector2i(34, 47), Vector2i(31, 48), {"lit_flag": "maze1_shortcut"})

	map.add_remark("PlateHint", Rect2i(11, 41, 13, 5), "maze_plate_hint")
	map.add_remark("CallHint", Rect2i(20, 34, 1, 1), "maze_call_hint", "maze1_wait_south")
	map.add_remark("CreviceHint", Rect2i(9, 25, 8, 8), "maze_crevice_hint", "", "maze1_spring")
	map.add_remark("PodHint", Rect2i(39, 22, 9, 3), "maze_pod_hint", "", "maze1_seed")
	map.add_remark("SeedDark", Rect2i(40, 21, 7, 4), "maze_seed_dark_1", "maze1_seed", "maze1_flower")
	map.add_checked(CaveLevel.OBJ + "hollow/rest_camp.tscn", CAMP)
	map.add_monsters(MONSTERS)
	map.add_puzzle_views()
	StoryNodes.add_intro(map.root, "maze_arrival", "labyrinth_entered")
	print("Przybycie z areny: ", arrival, "; z labyrinth_2: ", from_next)
	map.finish(NAME, arrival)
	quit()
