extends SceneTree
## Buduje labyrinth_3 (scenes/world/labyrinth_3.tscn), ostatnią mapę labiryntu: sala na scenkę zaraz za wejściem, krótka
## zagadka ze wszystkiego naraz i komora strażnika. Za nią wyjście do drzwi Drzewa.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_labyrinth_3.gd [-- --force],
## potem tools/art/paint_labyrinth.py, --import i jeszcze raz generator.

const NAME := "labyrinth_3"
const SIZE := Vector2i(72, 74)
const SEED := 73
const PREVIOUS := "res://scenes/world/labyrinth_2.tscn"
const PREVIOUS_ARRIVAL := Vector2i(46, 1)  ## wypisuje build_labyrinth_2.gd
const NEXT_MAP := "res://scenes/world/tree_door.tscn"
const NEXT_ARRIVAL := Vector2i(16, 24)

const HALL := Vector2i(32, 62)
const MIDDLE := Vector2i(32, 41)
const NICHE := Vector2i(19, 28)
const ISLAND := Vector2i(60, 41)
const HEART := Vector2i(32, 15)
const ROOMS := [
	[Vector2(HALL), Vector2(14, 8)], [Vector2(MIDDLE), Vector2(16, 8.5)], [Vector2(NICHE), Vector2(4.5, 2.6)],
	[Vector2(ISLAND), Vector2(8, 6.5)], [Vector2(HEART), Vector2(15, 8.5)],
]
const TUNNELS := [
	[HALL, Vector2i(32, 77)], [HALL, MIDDLE], [MIDDLE, ISLAND], [MIDDLE, HEART], [HEART, Vector2i(32, -4)],
]
const BRIDGE := Rect2i(49, 40, 3, 3)  ## cała szerokość korytarza, więc most leży na jego środku
const CAMP := Vector2i(21, 44)
## Miejsce scenki z Toriką i arena walki ze strażnikiem.
const SCENE_PLACE := Rect2i(27, 58, 11, 7)
const HEART_PLACE := Rect2i(25, 11, 15, 9)
const GUARDIAN := {"scene": "root_guardian", "cell": Vector2i(32, 12)}
const WAKES_AT := 6  ## z tylu kratek widać, że ściana oddycha
## Zniknięcie Suzu: Torika szuka, na ziemi leżą płatek i torba z bułkami; potem Torika wraca, skąd przyszła.
const SEEKER := Vector2i(32, 59)
const PETAL := Vector2i(34, 60)
const BUNS := Vector2i(35, 60)
const LOST := {
	needs_flag = "labyrinth_entered", done_flag = "suzu_lost", seeker = "MazeTorika", partner = "Partner", bag = "BunBag",
	bag_stop = Vector2i(33, 60), hero_stop = Vector2i(32, 63), partner_stop = Vector2i(33, 63),
	way_out = Vector2i(31, 71), out_direction = Vector2i.DOWN,
	calling = "lost_torika", finding = "lost_petal", goodbye = "lost_goodbye", after = "lost_after",
}
const SEARCH: Array[Vector2i] = [Vector2i(30, 60), Vector2i(32, 60)]
const GUARDIAN_FLAG := "root_guardian_beaten"
## [scena, nazwa, kratka, towarzysze].
const MONSTERS := [
	["rootling", "RootlingMiddle", Vector2i(38, 45), ["glow_moth"]],
]


func _initialize() -> void:
	if FileAccess.file_exists("res://scenes/world/%s.tscn" % NAME) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % NAME)
		quit(1)
		return
	var map := LabyrinthLevel.new("Labyrinth3", SIZE, SEED, ROOMS, TUNNELS)
	var arrival := map.add_way_back("ExitBack", PREVIOUS, PREVIOUS_ARRIVAL, false)
	map.add_way_on("ExitDoor", Vector2i.UP, NEXT_MAP, NEXT_ARRIVAL, GUARDIAN_FLAG)
	map.keep_open("Miejsce na scenkę", SCENE_PLACE)
	map.keep_open("Komora strażnika", HEART_PLACE)

	var crack := map.add_crevice("Crevice", Vector2i(19, 40), Vector2i(20, 28), "maze3_spring")
	map.add_vein("CreviceVein", crack, Vector2i(40, 37), {"lit_flag": "maze3_spring"})
	map.add_sap_pool("SapPool", Rect2i(41, 36, 4, 3), "maze3_spring")
	map.add_flower("LightFlower", Vector2i(43, 37), "maze3_flower")
	map.add_river("SeedRiver", Vector2i(49, 41), Vector2i(51, 41), BRIDGE, "maze3_seed")
	map.add_side_seed("SeedPod", BRIDGE, Vector2i.RIGHT, "maze3_seed")

	map.add_plate_gate("RootsHeart", Vector2i(32, 30), Vector2i.RIGHT, "maze3_heart", "maze3_heart_open")
	map.add_plate("PlateWest", Vector2i(27, 38), "maze3_heart", "maze3_wait_west", Vector2i(31, 30))
	map.add_plate("PlateEast", Vector2i(61, 41), "maze3_heart", "maze3_wait_east", Vector2i(33, 30))
	map.add_shut_roots("RootsDoor", Vector2i(32, 4), Vector2i.RIGHT, GUARDIAN_FLAG)

	map.add_remark("SeedSap", Rect2i(40, 39, 9, 4), "maze_seed_sap", "maze3_seed", "maze3_spring")
	map.add_remark("SeedDrained", Rect2i(38, 35, 11, 8), "maze_seed_drained", "maze3_spring", "maze3_flower")
	map.add_remark("BothHint", Rect2i(29, 32, 7, 4), "maze_both_hint", "", "maze3_heart_open")
	map.add_checked(CaveLevel.OBJ + "hollow/rest_camp.tscn", CAMP)
	map.add_monsters(MONSTERS)
	map.add_guardian(GUARDIAN.scene, GUARDIAN.cell)
	StoryNodes.add_approach(map.root, GUARDIAN.cell, WAKES_AT, "maze_guardian", "critical", "labyrinth_entered", "guardian_seen")
	StoryNodes.add_duo_moment(map.root, GUARDIAN_FLAG)
	map.add_story_person("maze_torika", SEEKER, Vector2i.DOWN, "", LOST.done_flag)
	map.place("labyrinth/lost_petal", "LostPetal", PETAL)
	map.place("labyrinth/bun_bag", "BunBag", BUNS)
	StoryNodes.add_lost_friend(map.root, LOST.merged({search_stops = SEARCH}))
	map.add_puzzle_views()
	print("Przybycie z labyrinth_2: ", arrival, "; strażnik: ", GUARDIAN.cell)
	map.finish(NAME, arrival)
	quit()
