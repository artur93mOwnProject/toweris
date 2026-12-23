extends SceneTree
## Buduje mapę stawu (scenes/world/pond.tscn): kręta ścieżka od wioski dochodzi do stawu z zatokami, wysepką
## i pomostem; od północy klify, wokół las o nierównym brzegu. Spokojne miejsce (bez potworów). Wyjście: zachód = wioska.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_pond.gd [-- --force]

const SCENE_PATH := "res://scenes/world/pond.tscn"
const SIZE := Vector2i(36, 24)
const SEED := 13
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 4
const PIER_SCENE := "res://scenes/world/objects/world/pier.tscn"
const BOULDER_SCENE := "res://scenes/world/objects/world/boulder.tscn"
const BENCH_SCENE := "res://scenes/world/objects/village/bench.tscn"
const VILLAGE_MAP := "res://scenes/world/village.tscn"
const VILLAGE_ARRIVAL := Vector2i(62, 17)  # wschodni brzeg wioski (build_village.gd wypisuje tę kratkę)

const PATH: Array[Vector2i] = [Vector2i(-2, 11), Vector2i(4, 11), Vector2i(8, 13), Vector2i(11, 10), Vector2i(12, 7),
		Vector2i(18, 6)]
const PATH_WIDTH := 3.0
## Kępy terenu: [środek, półosie]
const WATER := [
	[Vector2(20, 13), Vector2(6, 4.5)], [Vector2(28, 14), Vector2(5, 5)], [Vector2(25, 19), Vector2(4, 2.5)],
	[Vector2(14, 16), Vector2(4, 2.5)],
]
const ISLAND := [Vector2(25, 14), Vector2(2.2, 1.7)]
const ISLAND_BUSH := Vector2i(24, 14)
const CLIFFS := [
	[Vector2(12, 0), Vector2(5, 3)], [Vector2(28, 0), Vector2(6, 4)], [Vector2(35, 4), Vector2(3, 4)],
]
const WOODS := [
	[Vector2(3, 3), Vector2(5, 4)], [Vector2(20, 0), Vector2(4, 3)], [Vector2(2, 20), Vector2(6, 5)],
	[Vector2(12, 23), Vector2(6, 3)], [Vector2(22, 24), Vector2(7, 2)], [Vector2(33, 21), Vector2(5, 4)], [Vector2(36, 12), Vector2(2.5, 6)],
	[Vector2(18, 25), Vector2(22, 2.4)],
]
const PIER_X := 18  ## kolumna pomostu; rząd wynika z brzegu wody
const PIER_ROWS := Vector2i(6, 14)
const PIER_LENGTH := 4  ## kratki pomostu, po których się chodzi
const BENCH := Vector2i(16, 3)
const BOULDERS: Array[Vector2i] = [Vector2i(23, 6), Vector2i(6, 16)]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := TerrainMapBuilder.new("Pond", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_path(PATH, PATH_WIDTH)
	map.settle_paths()
	map.add_terrain("sea", _water(map, noise))
	map.add_terrain("cliff", map.blobs(CLIFFS, noise))
	map.paint_ground()
	_add_pier(map)
	map.add_checked(BENCH_SCENE, BENCH)
	for cell in BOULDERS:
		map.add_checked(BOULDER_SCENE, cell)
	map.place_nature("bush_round", ISLAND_BUSH)
	map.fill_woods(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.scatter_on_top("cliff", TerrainMapBuilder.TOP_SCENES, 0.08)
	map.scatter_shrubs(0.05)
	map.scatter_decorations(0.1)
	var west := map.edge_area(Vector2i.LEFT)
	map.add_exit("ExitVillage", west, VILLAGE_MAP, VILLAGE_ARRIVAL, Vector2i.LEFT)
	var start := MapBuilder.arrival_cell(west, Vector2i.LEFT)
	map.report_leaks(start, [west] as Array[Rect2i])
	print("Przybycie z wioski: ", start, " (obszar ", west, ")")
	map.add_ambience()
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


func _water(map: TerrainMapBuilder, noise: FastNoiseLite) -> Dictionary:
	var water := map.blobs(WATER, noise)
	for v: Vector2i in map.blobs([ISLAND], noise, 0.0):
		water.erase(v)
	return water


## Pomost zaczyna się na brzegu (najwyższa kratka wody w kolumnie PIER_X) i wchodzi w głąb stawu.
func _add_pier(map: TerrainMapBuilder) -> void:
	var pier := Rect2i(PIER_X, map.terrain_top("sea", PIER_X, PIER_ROWS), 1, PIER_LENGTH)
	map.carve_bridge(pier)
	map.add_bridge_sprite_at(PIER_SCENE, pier.position)
	map.reserve(Rect2i(pier.position + Vector2i(-1, -2), Vector2i(3, 2)))
	print("Pomost: ", pier)
