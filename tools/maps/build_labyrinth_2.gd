extends SceneTree
## Buduje labyrinth_2 (scenes/world/labyrinth_2.tscn), główną zagadkę labiryntu. Jedna dźwignia ma dwie nisze i przelewa sok:
## albo suchy jest korytarz na wschód, albo ten na północ, więc trzeba pociągnąć ją z obu stron. Na północy jeden stoi
## na płycie, a drugi idzie po światło dla nasiona. Na południowym wschodzie czeka para w kłopocie.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_labyrinth_2.gd [-- --force],
## potem tools/art/paint_labyrinth.py, --import i jeszcze raz generator.

const NAME := "labyrinth_2"
const SIZE := Vector2i(92, 72)
const SEED := 72
const PREVIOUS := "res://scenes/world/labyrinth_1.tscn"
const PREVIOUS_ARRIVAL := Vector2i(43, 1)  ## wypisuje build_labyrinth_1.gd
const NEXT_MAP := "res://scenes/world/labyrinth_3.tscn"
const NEXT_ARRIVAL := Vector2i(32, 72)  ## wypisuje build_labyrinth_3.gd

const START := Vector2i(46, 61)
const HUB := Vector2i(46, 44)
const WEST := Vector2i(16, 44)
const WEST_NICHE := Vector2i(12, 31)
const STASH := Vector2i(14, 61)
const EAST := Vector2i(76, 44)
const EAST_NICHE := Vector2i(86, 31)
const NORTH := Vector2i(77, 15)
const ALCOVE := Vector2i(63, 28)
const WAY_ON := Vector2i(46, 16)
const NOOK := Vector2i(76, 62)
const ROOMS := [
	[Vector2(START), Vector2(11, 6.5)], [Vector2(HUB), Vector2(13, 8)], [Vector2(WEST), Vector2(11, 8)],
	[Vector2(WEST_NICHE), Vector2(5, 2.8)], [Vector2(STASH), Vector2(7, 5)], [Vector2(EAST), Vector2(11, 7.5)],
	[Vector2(EAST_NICHE), Vector2(4, 2.8)], [Vector2(NORTH), Vector2(11, 6.5)], [Vector2(ALCOVE), Vector2(5.5, 4)],
	[Vector2(WAY_ON), Vector2(11, 6.5)], [Vector2(NOOK), Vector2(11, 7)],
]
const TUNNELS := [
	[START, Vector2i(46, 75)], [START, HUB], [HUB, WEST], [WEST, STASH], [HUB, EAST], [EAST, Vector2i(76, 15)],
	[ALCOVE, Vector2i(76, 28)], [Vector2i(76, 18), Vector2i(46, 18)], [WAY_ON, Vector2i(46, -4)],
	[WAY_ON, HUB], [EAST, NOOK],
]
const BRIDGE := Rect2i(59, 17, 3, 3)  ## cała szerokość korytarza, więc most leży na jego środku
const CAMP := Vector2i(39, 60)
## Para w kłopocie: Goro leży za korzeniem, Moku stoi obok. Są tu, póki bohater nie dojdzie do drzwi Drzewa.
const PAIR_PLACE := Rect2i(71, 60, 10, 5)
const TRAP := Vector2i(76, 62)
const PAIR_LEAVES := "exam_part_2_done"
const PAIR_HEARD := Rect2i(68, 42, 17, 9)  ## stąd słychać wołanie
## [scena, nazwa, kratka, towarzysze].
const MONSTERS := [
	["rootling", "RootlingHub", Vector2i(53, 41), ["glow_moth"]],
	["stump", "StumpStash", Vector2i(16, 58), []],
	["beetle", "BeetleEast", Vector2i(82, 46), ["bat"]],
	["glow_moth", "MothNorth", Vector2i(83, 13), ["bat"]],
]


func _initialize() -> void:
	if FileAccess.file_exists("res://scenes/world/%s.tscn" % NAME) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % NAME)
		quit(1)
		return
	var map := LabyrinthLevel.new("Labyrinth2", SIZE, SEED, ROOMS, TUNNELS)
	var arrival := map.add_way_back("ExitBack", PREVIOUS, PREVIOUS_ARRIVAL, false)
	var from_next := map.add_way_on("ExitOn", Vector2i.UP, NEXT_MAP, NEXT_ARRIVAL)

	map.add_plate_gate("RootsWest", Vector2i(30, 44), Vector2i.DOWN, "maze2_west")
	map.add_plate("PlateHub", Vector2i(37, 47), "maze2_west", "maze2_wait_hub", Vector2i(31, 44))
	map.add_plate("PlateWest", Vector2i(23, 47), "maze2_west", "maze2_wait_west", Vector2i(29, 44))

	map.add_crevice("CreviceWest", Vector2i(12, 42), Vector2i(13, 31), "maze2_spring", true)
	map.add_crevice("CreviceEast", Vector2i(84, 43), Vector2i(86, 31), "maze2_spring", true)
	map.add_sap("SapEast", Vector2i(61, 44), Vector2i(63, 44), "maze2_spring", false)
	map.add_sap("SapNorth", Vector2i(76, 32), Vector2i(76, 34), "maze2_spring", true)

	map.add_plate_gate("RootsAlcove", Vector2i(70, 28), Vector2i.DOWN, "maze2_alcove")
	map.add_plate("PlateNorth", Vector2i(80, 17), "maze2_alcove", "maze2_wait_north", Vector2i(71, 28))
	map.add_flower("LightFlower", Vector2i(62, 26), "maze2_flower")
	map.add_river("SeedRiver", Vector2i(59, 18), Vector2i(61, 18), BRIDGE, "maze2_seed")
	map.add_side_seed("SeedPod", BRIDGE, Vector2i.LEFT, "maze2_seed")
	map.add_remark("SeedDark", Rect2i(62, 16, 5, 5), "maze_seed_dark_2", "maze2_seed", "maze2_flower")

	map.add_shut_roots("RootsShortcut", Vector2i(46, 28), Vector2i.RIGHT, "maze2_shortcut")
	map.place("labyrinth/root_lever", "ShortcutLever", Vector2i(43, 19), {"flag": "maze2_shortcut"})
	map.add_vein("ShortcutVein", Vector2i(43, 19), Vector2i(46, 27), {"lit_flag": "maze2_shortcut"})

	map.add_checked(CaveLevel.OBJ + "labyrinth/stash.tscn", Vector2i(17, 62))
	map.add_checked(CaveLevel.OBJ + "hollow/rest_camp.tscn", CAMP)
	map.add_monsters(MONSTERS)
	map.keep_open("Wnęka na parę", PAIR_PLACE)
	map.place("labyrinth/trap_root", "TrapRoot", TRAP)
	map.add_story_person("maze_goro", TRAP + Vector2i.UP, Vector2i.DOWN, "", PAIR_LEAVES)
	map.add_story_person("maze_moku", TRAP + Vector2i(-3, -1), Vector2i.RIGHT, "", PAIR_LEAVES)
	map.add_remark("PairCall", PAIR_HEARD, "maze_pair_call", "", "pair_met")
	map.add_puzzle_views()
	print("Przybycie z labyrinth_1: ", arrival, "; z labyrinth_3: ", from_next)
	map.finish(NAME, arrival)
	quit()
