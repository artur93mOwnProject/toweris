extends SceneTree
## Buduje zalane galerie (scenes/world/hollow_2.tscn), drugi poziom sztolni: zastawki przelewają wodę między
## korytarzami, a korzenie czekają na światło.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hollow_2.gd [-- --force]

const NAME := "hollow_2"
const SIZE := Vector2i(80, 62)
const SEED := 41
const UP_MAP := "res://scenes/world/hollow.tscn"
const UP_ARRIVAL := Vector2i(46, 14)  ## pod szybem przy źródle (build_hollow.gd)
const DOWN_MAP := "res://scenes/world/hollow_3.tscn"
const DOWN_ARRIVAL := Vector2i(14, 44)  ## pod drabiną (build_hollow_3.gd wypisuje tę kratkę)

const CAMP := Vector2i(12, 12)
const HUB := Vector2i(38, 12)
const PUMPS := Vector2i(67, 12)
const LOW := Vector2i(14, 35)
const BASIN := Vector2i(40, 35)
const VALVE := Vector2i(67, 35)
const WEST := Vector2i(14, 53)
const SHAFT := Vector2i(60, 53)
const ROOMS := [
	[Vector2(CAMP), Vector2(9, 5)], [Vector2(HUB), Vector2(11, 6.5)], [Vector2(PUMPS), Vector2(10, 6)],
	[Vector2(LOW), Vector2(10, 6)], [Vector2(BASIN), Vector2(11, 6.5)], [Vector2(VALVE), Vector2(9, 6)],
	[Vector2(WEST), Vector2(9, 5)], [Vector2(SHAFT), Vector2(11, 5)],
]
const TUNNELS := [
	[CAMP, HUB], [HUB, PUMPS], [PUMPS, VALVE],
	[Vector2i(32, 12), Vector2i(32, 23), Vector2i(14, 23), LOW],
	[LOW, BASIN], [LOW, WEST],
	[BASIN, Vector2i(46, 35), Vector2i(46, 53), SHAFT],
]
## Droga: na wschód po zastawkę B (latarnia u pomp odsuwa korzenie), iskra z powrotem do ręki, zastawka A odcina
## wschód i osusza drogę na zachód, za korzeniami zastawka C osusza latarnię w niecce, a ta otwiera szyb.
const LEVER_A := "galleries_lever_hub"
const LEVER_B := "galleries_lever_east"
const LEVER_C := "galleries_lever_west"
const LEVERS := [["LeverHub", Vector2i(34, 9), LEVER_A], ["LeverEast", Vector2i(70, 33), LEVER_B], ["LeverWest", Vector2i(10, 52), LEVER_C]]
const LAMPS := {"LampPumps": Vector2i(64, 16), "LampLow": Vector2i(18, 38), "LampBasin": Vector2i(42, 39)}
const PROPS := [["mine/ore_cart", Vector2i(7, 13)], ["woodpile", Vector2i(16, 14)], ["mine/tool_rack", Vector2i(41, 9)],
		["mine/cart_spilled", Vector2i(56, 55)]]
const MONSTERS := [
	["bat", "BatPairHub", Vector2i(40, 15), ["bat"]],
	["beetle", "BeetleBatPumps", Vector2i(70, 14), ["bat"]],
	["beetle", "BeetlePairValve", Vector2i(65, 32), ["beetle"]],
	["stump", "StumpBatLow", Vector2i(10, 33), ["bat"]],
	["bat", "BatsWest", Vector2i(13, 55), ["bat", "bat"]],
	["wolf", "WolfPairBasin", Vector2i(36, 33), ["wolf"]],
	["wolf", "WolfStumpShaft", Vector2i(54, 52), ["stump"]],
]


func _initialize() -> void:
	if FileAccess.file_exists("res://scenes/world/%s.tscn" % NAME) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % NAME)
		quit(1)
		return
	var map := CaveLevel.new("Hollow2", SIZE, SEED, ROOMS, TUNNELS)
	var ladder := map.top_floor(CAMP + Vector2i(2, 0))
	map.add_hole("hollow/ladder_up", "ExitUp", ladder, UP_MAP, UP_ARRIVAL)
	map.add_hole("hollow/shaft_down", "ExitDown", SHAFT + Vector2i(3, 0), DOWN_MAP, DOWN_ARRIVAL)
	for lever: Array in LEVERS:
		map.place("hollow/sluice_lever", lever[0], lever[1], {"flag": lever[2]})
	map.add_channel("WaterWestRoad", Vector2i(20, 23), Vector2i(26, 23), LEVER_A, false)
	map.add_channel("WaterEastRoad", Vector2i(51, 12), Vector2i(55, 12), LEVER_A, true)
	map.add_channel("WaterLowRoad", Vector2i(25, 35), Vector2i(28, 35), LEVER_B, false)
	map.add_flood("WaterValvePool", Rect2i(61, 36, 4, 3), LEVER_B, true)
	map.add_flood("WaterBasin", Rect2i(39, 37, 6, 4), LEVER_C, false)
	map.add_flood("WaterWestPool", Rect2i(16, 54, 4, 2), LEVER_C, true)
	map.add_gate("RootsEast", Vector2i(67, 24), Vector2i.RIGHT)
	map.add_gate("RootsWest", Vector2i(14, 44), Vector2i.RIGHT)
	map.add_gate("RootsShaft", Vector2i(46, 45), Vector2i.RIGHT)
	for lamp: String in LAMPS:
		map.place("hollow/ember_lamp", lamp, LAMPS[lamp], {"lit_flag": "galleries_" + lamp.to_snake_case()})
	map.add_checked(CaveLevel.OBJ + "hollow/rest_camp.tscn", Vector2i(10, 10))
	map.place("hollow/miners_stash", "StashPumps", Vector2i(72, 10), {"done_flag": "stash_pumps_taken"})
	map.place("hollow/journal_chest", "Journal", Vector2i(18, 51))
	map.place("hollow/miners_lamp", "MinersLamp", Vector2i(59, 51))
	for prop: Array in PROPS:
		map.add_checked(CaveLevel.OBJ + (prop[0] as String) + ".tscn", prop[1])
	map.add_monsters(MONSTERS)
	map.add_puzzle_views()
	map.add_intro("res://data/dialogues/galleries_intro.tres", "galleries_intro_seen")
	print("Przybycie z góry: ", ladder + Vector2i.DOWN, "; z dołu: ", SHAFT + Vector2i(3, 1))
	map.finish(NAME, ladder + Vector2i.DOWN)
	quit()
