extends SceneTree
## Buduje mapę skałek (scenes/world/rocks.tscn): kręta dolina między piętrowymi górami, pod ścianami skały
## do wspinaczki i głazy, a wśród nich krążące slime'y (widoczne potwory, jak w lesie). Wyjście: wschód = dom bohatera.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_rocks.gd [-- --force]

const SCENE_PATH := "res://scenes/world/rocks.tscn"
const SIZE := Vector2i(36, 24)
const SEED := 11
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const WORLD_DIR := "res://scenes/world/objects/world/"
const SLIME_SCENE := "res://scenes/monsters/slime.tscn"
const HOME_MAP := "res://scenes/world/home.tscn"
const HOME_ARRIVAL := Vector2i(1, 10)  # zachodni brzeg mapy domu (ExitRocks w build_home.gd)

const PATH: Array[Vector2i] = [Vector2i(38, 14), Vector2i(29, 15), Vector2i(25, 13), Vector2i(20, 14), Vector2i(17, 17),
		Vector2i(12, 17), Vector2i(10, 13), Vector2i(13, 11)]
const PATH_WIDTH := 3.0
## Piętra gór od najniższego, każde z kęp [środek, półosie]
const HILLS := [
	[[Vector2(3, 1), Vector2(9, 7)], [Vector2(15, -1), Vector2(6, 5)], [Vector2(28, -1), Vector2(9, 7)],
		[Vector2(1, 17), Vector2(5, 2)], [Vector2(25, 19), Vector2(5.5, 1.6)]],
	[[Vector2(2, -1), Vector2(7, 6)], [Vector2(28, -2), Vector2(6, 5)]],
	[[Vector2(1, -3), Vector2(5, 5)], [Vector2(28, -4), Vector2(4, 4)]],
]
const WOODS := [
	[Vector2(0, 12), Vector2(3, 6)], [Vector2(13, 25), Vector2(10, 2.4)],
	[Vector2(34, 21), Vector2(5, 4)], [Vector2(34, 7), Vector2(3.5, 4)], [Vector2(29, 8), Vector2(1.8, 1.5)],
]
const CLIMBING_COLUMNS: Array[int] = [12, 22]  ## skały do wspinaczki stoją tuż pod północną ścianą
const CLIMBING_ALONE := Vector2i(17, 10)
const NORTH_ROW := 9  ## najniższy rząd, w którym szukamy północnej ściany
const VINES := 0.2  ## szansa na pnącze na kratce ściany
const PLANTS := 0.2  ## szansa na roślinę na kratce półki
const BOULDERS: Array[Vector2i] = [Vector2i(28, 10), Vector2i(3, 11), Vector2i(16, 20)]
const SLIMES: Array[Vector2i] = [Vector2i(9, 19), Vector2i(19, 19), Vector2i(31, 11)]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Rocks", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_path(PATH, PATH_WIDTH)
	map.settle_paths()
	map.add_hills(map.tiers(HILLS, noise))
	map.paint_ground()
	for x in CLIMBING_COLUMNS:
		var foot := maxi(map.hill_foot(x, NORTH_ROW), map.hill_foot(x + 1, NORTH_ROW))
		map.add_checked(WORLD_DIR + "climbing_rock.tscn", Vector2i(x, foot + 2))
	map.add_checked(WORLD_DIR + "climbing_rock.tscn", CLIMBING_ALONE)
	for cell in BOULDERS:
		map.add_checked(WORLD_DIR + "boulder.tscn", cell)
	for cell in SLIMES:
		if not map.is_free(cell):
			push_error("Slime na zajętej kratce %s" % cell)
		map.reserve(Rect2i(cell, Vector2i.ONE).grow(1))
	map.fill_woods(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.hang_vines(VINES)
	PlacePainting.dress(map, "rocks")
	map.plant_shelves(PLANTS)
	map.scatter_shrubs(0.06)
	map.scatter_decorations(0.07)
	var east := map.edge_area(Vector2i.RIGHT)
	map.add_exit("ExitHome", east, HOME_MAP, HOME_ARRIVAL, Vector2i.RIGHT)
	var start := MapBuilder.arrival_cell(east, Vector2i.RIGHT)
	map.report_leaks(start, [east] as Array[Rect2i])
	print("Przybycie z domu: ", start, " (obszar ", east, ")")
	for i in SLIMES.size():
		map.add_monster(SLIME_SCENE, "Slime%d" % (i + 1), SLIMES[i])
	map.add_ambience()
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()
