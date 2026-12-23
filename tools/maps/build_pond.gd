extends SceneTree
## Buduje mapę stawu (scenes/world/pond.tscn): ścieżka od wioski dochodzi do dużego stawu z pomostem,
## przy brzegu ławka i głazy. Spokojne miejsce (bez potworów). Wyjście: zachód = wioska.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_pond.gd [-- --force]

const SCENE_PATH := "res://scenes/world/pond.tscn"
const SIZE := Vector2i(36, 24)
const PIER_SCENE := "res://scenes/world/objects/world/pier.tscn"
const BOULDER_SCENE := "res://scenes/world/objects/world/boulder.tscn"
const BENCH_SCENE := "res://scenes/world/objects/village/bench.tscn"
const VILLAGE_MAP := "res://scenes/world/village.tscn"
const VILLAGE_ARRIVAL := Vector2i(62, 17)  # wschodni brzeg wioski (build_village.gd wypisuje tę kratkę)

const PATH := [Vector2i(-2, 11), Vector2i(8, 11), Vector2i(15, 7), Vector2i(22, 6)]
const PATH_WIDTH := 3.0
const POND_CENTER := Vector2i(23, 15)
const POND_RADIUS := Vector2i(10, 7)
const PIER := Rect2i(22, 7, 1, 4)  ## kratki pomostu, po których się chodzi
const BENCH := Vector2i(16, 5)
const BOULDERS: Array[Vector2i] = [Vector2i(28, 6), Vector2i(10, 17)]
const CLEARING := Rect2i(8, 3, 25, 20)


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := VillageMapBuilder.new("Pond", SIZE, 13)
	var path: Array[Vector2i] = []
	path.assign(PATH)
	map.add_path(path, PATH_WIDTH)
	map.add_pond(POND_CENTER, POND_RADIUS)
	map.paint_ground()
	map.carve_bridge(PIER)
	map.add_bridge_sprite_at(PIER_SCENE, PIER.position)
	map.add_object(BENCH_SCENE, BENCH)
	for cell in BOULDERS:
		map.add_object(BOULDER_SCENE, cell)
	map.reserve(CLEARING)
	map.forest_border()
	map.scatter_nature_trees(Rect2i(3, 3, SIZE.x - 6, SIZE.y - 6), 0.85)
	map.seal_border()
	map.scatter_shrubs(0.04)
	map.scatter_decorations(0.08)
	var west := map.edge_area(Vector2i.LEFT)
	map.add_exit("ExitVillage", west, VILLAGE_MAP, VILLAGE_ARRIVAL, Vector2i.LEFT)
	var start := MapBuilder.arrival_cell(west, Vector2i.LEFT)
	map.report_leaks(start, [west] as Array[Rect2i])
	print("Przybycie z wioski: ", start, " (obszar ", west, ")")
	map.add_ambience()
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()
