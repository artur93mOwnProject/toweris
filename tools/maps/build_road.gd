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
	[[Vector2(8, 0), Vector2(11, 6)], [Vector2(22, -2), Vector2(9, 6)], [Vector2(35, 0), Vector2(8, 7)], [Vector2(50, 1), Vector2(11, 8)]],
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
	Rect2i(NICHE - 1, 4, 3, 7), Rect2i(NICHE - 2, 4, 5, 2), Rect2i(42, 11, 11, 3), Rect2i(36, 21, 11, 3), Rect2i(43, 13, 3, 10),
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
	map.add_ambience(true)
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()
