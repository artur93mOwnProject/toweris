extends SceneTree
## Buduje serce korzenia (scenes/world/hollow_3.tscn), dno sztolni: promień latarni sygnałowej prowadzony lustrami
## z bursztynu otwiera korzenie, a na końcu czeka Stary Odyniec, klin i winda na górę.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hollow_3.gd [-- --force]

const NAME := "hollow_3"
const SIZE := Vector2i(72, 56)
const SEED := 57
const UP_MAP := "res://scenes/world/hollow_2.tscn"
const UP_ARRIVAL := Vector2i(63, 54)  ## przy szybie (build_hollow_2.gd wypisuje tę kratkę)
const TOP_MAP := "res://scenes/world/hollow.tscn"
const TOP_ARRIVAL := Vector2i(39, 39)  ## przed windą obok wejścia do sztolni (build_hollow.gd)

const START := Vector2i(12, 46)
const TURN := Vector2i(36, 46)
const EAST := Vector2i(60, 46)
const STASH := Vector2i(12, 26)
const CROSS := Vector2i(36, 26)
const CORNER := Vector2i(60, 26)
const HEART := Vector2i(36, 8)
const ROOMS := [
	[Vector2(START), Vector2(9, 5.5)], [Vector2(TURN), Vector2(9.5, 6)], [Vector2(EAST), Vector2(9.5, 6)],
	[Vector2(STASH), Vector2(8, 5)], [Vector2(CROSS), Vector2(10, 6)], [Vector2(CORNER), Vector2(9, 6)],
	[Vector2(HEART), Vector2(15, 6.5)],
]
const TUNNELS := [[START, TURN], [TURN, EAST], [TURN, CROSS], [STASH, CROSS], [CROSS, CORNER], [CORNER, EAST], [CROSS, HEART]]
## Pierwszy promień (rząd 45) idzie lustrami przez skrzyżowanie do skrytki albo na wschód. Tam druga latarnia świeci
## z powrotem (rząd 47) na lustro przy pierwszym, a ono posyła promień kolumną 34 aż do serca.
const SIGNALS := [["SignalStart", Vector2i(6, 45), Vector2i.RIGHT], ["SignalEast", Vector2i(65, 47), Vector2i.LEFT]]
const MIRRORS := [  # [nazwa, kratka, czy na początku stoi jak „/”]
	["MirrorTurn", Vector2i(36, 45), false], ["MirrorCross", Vector2i(36, 26), false],
	["MirrorCorner", Vector2i(60, 26), true], ["MirrorHeart", Vector2i(34, 47), true],
]
const GATES := [
	["RootsStart", Vector2i(24, 46), Vector2i.DOWN], ["RootsTurn", Vector2i(36, 36), Vector2i.RIGHT],
	["RootsStash", Vector2i(23, 26), Vector2i.DOWN], ["RootsCorner", Vector2i(48, 26), Vector2i.DOWN],
	["RootsEast", Vector2i(60, 36), Vector2i.RIGHT], ["RootsBack", Vector2i(48, 46), Vector2i.DOWN],
	["RootsHeart", Vector2i(36, 17), Vector2i.RIGHT],
]
const PROPS := [["mine/ore_cart", Vector2i(10, 48)], ["mine/tool_rack", Vector2i(56, 42)], ["mine/amber_crates", Vector2i(29, 11)]]
const MONSTERS := [
	["wolf", "WolfBeetleTurn", Vector2i(40, 49), ["beetle"]],
	["bat", "BatsStash", Vector2i(15, 28), ["bat", "bat"]],
	["stump", "StumpWolfCorner", Vector2i(63, 23), ["wolf"]],
	["beetle", "BeetlePairEast", Vector2i(56, 49), ["beetle"]],
	["old_boar", "OldBoar", Vector2i(36, 9), []],
]


func _initialize() -> void:
	if FileAccess.file_exists("res://scenes/world/%s.tscn" % NAME) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % NAME)
		quit(1)
		return
	var map := CaveLevel.new("Hollow3", SIZE, SEED, ROOMS, TUNNELS)
	var ladder := map.top_floor(START + Vector2i(2, 0))
	map.add_hole("hollow/ladder_up", "ExitUp", ladder, UP_MAP, UP_ARRIVAL)
	for gate: Array in GATES:
		map.add_gate(gate[0], gate[1], gate[2])
	for signal_lamp: Array in SIGNALS:
		map.place("hollow/signal_lamp", signal_lamp[0], signal_lamp[1],
				{"lit_flag": "heart_" + (signal_lamp[0] as String).to_snake_case(), "beam": signal_lamp[2]})
	for mirror: Array in MIRRORS:
		map.place("hollow/amber_mirror", mirror[0], mirror[1],
				{"flag": "heart_" + (mirror[0] as String).to_snake_case(), "starts_slash": mirror[2]})
	map.place("hollow/rest_camp", "RestCamp", Vector2i(41, 29))
	map.place("hollow/miners_stash", "StashHeart", Vector2i(8, 25), {"done_flag": "stash_heart_taken"})
	map.place("hollow/iron_wedge", "IronWedge", Vector2i(31, 7))
	map.place("hollow/tired_boar", "TiredBoar", Vector2i(36, 9))
	map.place("hollow/father_mark", "FatherMark", map.top_floor(Vector2i(41, 8)) + Vector2i.UP)
	var lift := map.top_floor(Vector2i(45, 8)) + Vector2i.DOWN
	map.add_lift(lift, TOP_MAP, TOP_ARRIVAL, "res://data/dialogues/lift_locked.tres")
	for prop: Array in PROPS:
		map.add_checked(CaveLevel.OBJ + (prop[0] as String) + ".tscn", prop[1])
	map.add_monsters(MONSTERS)
	map.add_puzzle_views()
	map.add_intro("res://data/dialogues/heart_intro.tres", "heart_intro_seen")
	print("Przybycie z góry: ", ladder + Vector2i.DOWN, "; przed windą: ", lift + Vector2i.DOWN)
	map.finish(NAME, ladder + Vector2i.DOWN)
	quit()
