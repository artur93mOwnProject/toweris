extends SceneTree
## Buduje mapę skałek (scenes/world/rocks.tscn): ściana skalna u góry, pod nią skały do wspinaczki i głazy,
## wśród nich krążące slime'y (widoczne potwory, jak w lesie). Wyjście: wschód = dom bohatera.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_rocks.gd [-- --force]

const SCENE_PATH := "res://scenes/world/rocks.tscn"
const SIZE := Vector2i(36, 24)
const WORLD_DIR := "res://scenes/world/objects/world/"
const SLIME_SCENE := "res://scenes/monsters/slime.tscn"
const HOME_MAP := "res://scenes/world/home.tscn"
const HOME_ARRIVAL := Vector2i(1, 10)  # zachodni brzeg mapy domu (ExitRocks w build_home.gd)
const PLATEAU := 3  ## rzędy płaskowyżu nad ścianą
const CLEARING := Rect2i(5, 5, 26, 15)  ## pole pod skałami: bez losowych drzew

const PATH := [Vector2i(38, 14), Vector2i(29, 15), Vector2i(20, 12), Vector2i(13, 10), Vector2i(9, 9)]
const PATH_WIDTH := 3.0
const OBJECTS := [
	["climbing_rock", Vector2i(6, 6)],
	["climbing_rock", Vector2i(11, 6)],
	["climbing_rock", Vector2i(17, 6)],
	["boulder", Vector2i(24, 7)],
	["boulder", Vector2i(8, 16)],
	["boulder", Vector2i(16, 18)],
	["boulder", Vector2i(27, 19)],
	["climbing_rock", Vector2i(28, 7)],
]
const SLIMES: Array[Vector2i] = [Vector2i(14, 15), Vector2i(23, 17), Vector2i(10, 11)]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := VillageMapBuilder.new("Rocks", SIZE, 11)
	var path: Array[Vector2i] = []
	path.assign(PATH)
	map.add_path(path, PATH_WIDTH)
	map.paint_ground()
	map.add_cliff(PLATEAU)
	for entry: Array in OBJECTS:
		map.add_object(WORLD_DIR + (entry[0] as String) + ".tscn", entry[1])
	map.reserve(CLEARING)
	map.forest_border()
	map.scatter_nature_trees(Rect2i(3, 6, SIZE.x - 6, SIZE.y - 9), 0.8)
	map.seal_border()
	map.scatter_shrubs(0.05)
	map.scatter_decorations(0.04)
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
