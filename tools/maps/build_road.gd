extends SceneTree
## Buduje trakt do Wakaby (scenes/world/road.tscn) między obozem a stolicą: droga z zachodu na wschód pod północnymi
## skałami, na południu las. Wyjścia: zachód = obóz, wschód = Wakaba (z niej powrotu nie ma).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_road.gd [-- --force], potem
## python3 tools/art/paint_places.py road, --import i jeszcze raz generator (PlacePainting).

const SCENE_PATH := "res://scenes/world/road.tscn"
const SIZE := Vector2i(60, 30)
const SEED := 97
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const OBJ := "res://scenes/world/objects/"
const CAMP := "res://scenes/world/camp.tscn"
const CAMP_ARRIVAL := Vector2i(38, 16)  ## przy wschodnim brzegu obozu (build_camp.gd wypisuje tę kratkę)
const WAKABA := "res://scenes/world/wakaba.tscn"
const WAKABA_ARRIVAL := Vector2i(1, 25)  ## przy zachodnim brzegu stolicy (build_wakaba.gd wypisuje tę kratkę)

const ROAD: Array[Vector2i] = [Vector2i(-2, 18), Vector2i(8, 18), Vector2i(16, 15), Vector2i(28, 15), Vector2i(36, 17),
		Vector2i(46, 16), Vector2i(54, 15), Vector2i(62, 15)]
const ROAD_WIDTH := 3.0
const TEA_PLAZA := Vector2i(23, 12)
const TEA_PLAZA_RADIUS := Vector2i(5, 3)
## Skały na północy; ta na wschodzie ma wnękę ze schowkiem latarnika.
const HILLS := [
	[[Vector2(8, 0), Vector2(11, 6)], [Vector2(22, -2), Vector2(9, 6)], [Vector2(35, 0), Vector2(8, 7)], [Vector2(50, 1), Vector2(12, 11)]],
	[[Vector2(5, -1), Vector2(5, 4)], [Vector2(57, -1), Vector2(6, 5)]],
]
const WOODS := [
	[Vector2(4, 27), Vector2(8, 4)], [Vector2(19, 29), Vector2(9, 4)], [Vector2(34, 29), Vector2(6, 3)], [Vector2(48, 29), Vector2(9, 3)],
	[Vector2(58, 25), Vector2(5, 6)], [Vector2(1, 10), Vector2(3, 4)],
]
const NICHE := 50  ## kolumna wnęki
const GATE_ROW := 8
## Wolna wnęka z dojściem i kratki, którymi biegnie promień.
const CLEAR: Array[Rect2i] = [
	Rect2i(17, 6, 12, 7), Rect2i(NICHE - 1, 4, 3, 7), Rect2i(42, 12, 11, 3), Rect2i(36, 21, 11, 3), Rect2i(43, 13, 3, 10),
]
const HIGAN := "res://scenes/world/npcs/road_higan.tscn"
const MEETING_COLUMN := 53  ## tu dogania bohatera Higan; dalej na wschód niż schowek i potwory
const HIGAN_ENTRY := Vector2i(45, 16)
const HIGAN_WAY_OUT := Vector2i(58, 15)
const MET_FLAG := "higan_met_road"
const CITY_SPOT := Vector2i(57, 15)  ## tu widać już dachy stolicy
const SIGN_EAST := Vector2i(54, 12)
## Kandydaci w drodze do stolicy: [scena, przystanki, spojrzenia].
const WALKERS := [
	["road_walker_a", [Vector2i(52, 15)], [Vector2i.RIGHT]],
	["road_walker_b", [Vector2i(48, 14)], [Vector2i.RIGHT, Vector2i.DOWN]],
	["road_walker_c", [Vector2i(57, 16)], [Vector2i.RIGHT, Vector2i.LEFT]],
]
## Herbaciarnia: chata, przed nią staruszka i ławka.
const TEA_OBJECTS := [
	["village/house_thatched", Vector2i(21, 9)], ["village/barrels", Vector2i(16, 11)], ["village/lantern_right", Vector2i(19, 11)],
	["road_bench", Vector2i(27, 11)], ["road_notice", Vector2i(9, 15)],
]
const PEOPLE := [
	["road_tea_woman", [Vector2i(24, 11)], [Vector2i.DOWN, Vector2i.DOWN, Vector2i.LEFT]],
	["road_bloomless", [Vector2i(35, 14)], [Vector2i.DOWN, Vector2i.LEFT]],
]
## Schowek latarnika: latarnia sygnałowa i trzy bursztynowe lustra prowadzą światło do korzeni przy wnęce.
const LAMP := Vector2i(38, 22)
const STONE := Vector2i(36, 22)  ## słupek z rymowanką latarnika
const MIRRORS := [  # [nazwa, kratka, czy na początku stoi jak „/”]
	["MirrorGrass", Vector2i(44, 22), false], ["MirrorRoad", Vector2i(44, 13), true], ["MirrorRocks", Vector2i(NICHE, 13), false],
]
const MONSTERS_DIR := "res://scenes/monsters/"
const WANDER := 2  ## małe, żeby nie wchodziły na drogę: każdą walkę da się ominąć
## [scena, nazwa, kratka, towarzysze].
const MONSTERS := [
	["boar", "RoadBoar", Vector2i(12, 21), []],
	["mushroom", "RoadMushroom", Vector2i(28, 22), ["slime"]],
	["wolf", "RoadWolf", Vector2i(51, 22), []],
]
const SHRUB_CHANCE := 0.04
const DECORATION_CHANCE := 0.09


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Road", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_path(ROAD, ROAD_WIDTH)
	map.add_plaza(TEA_PLAZA, TEA_PLAZA_RADIUS)
	map.settle_paths()
	for area in CLEAR:
		map.keep_clear(area)
	map.add_hills(map.tiers(HILLS, noise))
	map.paint_ground()
	var west := map.edge_area(Vector2i.LEFT)
	var east := map.edge_area(Vector2i.RIGHT)
	for entry: Array in TEA_OBJECTS:
		map.add_object(OBJ + (entry[0] as String) + ".tscn", entry[1])
	map.add_object(OBJ + "road_sign_east.tscn", SIGN_EAST)
	for walker: Array in PEOPLE + WALKERS:
		map.add_person([walker[0], walker[1], walker[2], "", ""])
	_add_puzzle(map)
	map.fill_woods(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.hang_vines(0.2)
	PlacePainting.dress(map, "road")
	map.plant_shelves(0.2)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	map.add_exit("ExitCamp", west, CAMP, CAMP_ARRIVAL, Vector2i.LEFT)
	map.add_exit("ExitCapital", east, WAKABA, WAKABA_ARRIVAL, Vector2i.RIGHT)
	var start := MapBuilder.arrival_cell(west, Vector2i.LEFT)
	map.report_leaks(start, [west, east] as Array[Rect2i])
	print("Przybycie z obozu: ", start, " (", west, "), z Wakaby (test): ", MapBuilder.arrival_cell(east, Vector2i.RIGHT), " (", east, ")")
	_add_monsters(map)
	map.add_puzzle_views(false)
	map.add_ambience(true)
	StoryNodes.add_road_meeting(map.root, {spot = Vector2i(MEETING_COLUMN, 0), sets_flag = MET_FLAG, walker = load(HIGAN),
			entry = HIGAN_ENTRY, way_out = HIGAN_WAY_OUT, dialogue = "capital_arrival", meeting = "capital_meeting",
			vein = "capital_vein", farewell = "capital_farewell"})
	StoryNodes.add_approach(map.root, CITY_SPOT, 1, "road_city", "", MET_FLAG, "road_city_seen")
	map.root.get_node("RoadCitySeen").set("shakes", false)
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


## Potwory z boku drogi; każdy znika po pierwszej wygranej.
func _add_monsters(map: HillMapBuilder) -> void:
	for entry: Array in MONSTERS:
		var monster := map.add_monster(MONSTERS_DIR + (entry[0] as String) + ".tscn", entry[1], entry[2])
		monster.set("wander_radius", WANDER)
		monster.set("defeat_flag", (entry[1] as String).to_snake_case() + "_defeated")
		var companions: Array[PackedScene] = []
		for companion: String in entry[3]:
			companions.append(load(MONSTERS_DIR + companion + ".tscn"))
		monster.set("companions", companions)


func _add_puzzle(map: HillMapBuilder) -> void:
	map.add_object(OBJ + "road_stone.tscn", STONE)
	_place(map, "hollow/ember_lamp", "RoadLamp", LAMP, {"lit_flag": "road_lamp", "beam": Vector2i.RIGHT})
	for mirror: Array in MIRRORS:
		_place(map, "hollow/amber_mirror", mirror[0], mirror[1],
				{"flag": "road_" + (mirror[0] as String).to_snake_case(), "starts_slash": mirror[2]})
	_place(map, "hollow/root_gate", "RoadRoots", Vector2i(NICHE - 2, GATE_ROW),
			{"footprint": Rect2i(0, 0, 5, 1), "calm_flag": "road_stash_taken"})
	_place(map, "ruins/ruins_chest", "RoadChest", Vector2i(NICHE, 4), {"talk": load("res://data/talks/road_chest.tres")})
	map.reserve(Rect2i(NICHE - 1, 4, 3, 7))
	map.reserve(Rect2i(LAMP.x, LAMP.y, MIRRORS[0][1].x - LAMP.x, 1))
	map.reserve(Rect2i(MIRRORS[1][1].x, MIRRORS[1][1].y, NICHE - MIRRORS[1][1].x, 1))


func _place(map: HillMapBuilder, scene: String, node_name: String, c: Vector2i, values: Dictionary) -> void:
	var node := map.add_object(OBJ + scene + ".tscn", c)
	node.name = node_name
	for key: String in values:
		node.set(key, values[key])
