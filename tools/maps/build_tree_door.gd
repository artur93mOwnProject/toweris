extends SceneTree
## Buduje polanę przed drzwiami Hanataki (scenes/world/tree_door.tscn): trzecia część egzaminu, Liść i Karta Cruxera.
## Pień z drzwiami i korzeniami obejmującymi plac maluje tools/art/paint_tree_door.py; stąd też biorą się kratki, na
## które nie da się wejść. Światło drzwi rozjaśnia TreeDoor. Wejście z labiryntu na START, wyjście na południe do Wakaby.
##
## Uruchomienie: python3 tools/art/paint_tree_door.py, dwa razy --import, potem
## godot --headless --path . --script res://tools/maps/build_tree_door.gd [-- --force]

const SCENE_PATH := "res://scenes/world/tree_door.tscn"
const SIZE := Vector2i(33, 27)  ## jak SIZE w paint_tree_door.py
const SEED := 83
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const CELLS := "res://art/pixellab/world/places/tree_door_cells.json"
const PAINTING := "res://assets/world/tree_door_terrain.png"
const DOOR := "res://scenes/world/objects/tree_door/tree_door.tscn"
const LEAVES := "res://scenes/world/ambience/falling_leaves.tscn"
const DAWN := "res://scripts/licence/dawn_light.gd"
const TRIAL := "res://scripts/licence/leaf_trial.gd"
const ENDING := "res://scripts/licence/chapter_ending.gd"
const TURNS: Array[String] = ["res://data/licence/higan_sayo.tres", "res://data/licence/goro_moku.tres"]
const LANTERN := "res://scenes/world/objects/village/lantern"
const DOOR_CELL := Vector2i(16, 10)
const START := Vector2i(16, 24)
const WAKABA := "res://scenes/world/wakaba.tscn"
const WAKABA_ARRIVAL := Vector2i(34, 20)
const LICENCE := "licence_earned"

## Plac i droga w wierzchołkach, równo po obu stronach osi drzwi (środek kratki 16).
const PLAZA: Array[Vector2i] = [Vector2i(16, 14), Vector2i(17, 14)]
const PLAZA_RADIUS := Vector2i(7, 3)
const ROAD := Rect2i(15, 13, 4, 15)
const PROPS := [[LANTERN, Vector2i(11, 11)], [LANTERN, Vector2i(21, 11)], [LANTERN, Vector2i(13, 21)], [LANTERN, Vector2i(20, 21)]]
## [scena, kratka, spojrzenia, od flagi, do flagi]
const PEOPLE := [
	["wakaba_clerk", Vector2i(16, 11), [Vector2i.DOWN], "", LICENCE],
	["wakaba_ring_warden", Vector2i(19, 11), [Vector2i.DOWN, Vector2i.LEFT], "", LICENCE],
	["wakaba_higan", Vector2i(9, 14), [Vector2i.RIGHT], "", LICENCE],
	["wakaba_sash", Vector2i(12, 14), [Vector2i.RIGHT, Vector2i.UP], "", LICENCE],
	["wakaba_miners_child", Vector2i(20, 14), [Vector2i.LEFT, Vector2i.UP], "pair_helped", LICENCE],
	["wakaba_moss_hood", Vector2i(23, 14), [Vector2i.LEFT], "pair_helped", LICENCE],
	["door_asebi", Vector2i(17, 24), [Vector2i.UP], "", "chapter_1_done"],
]
const WOODS := [
	[Vector2(3, 24), Vector2(7, 3)], [Vector2(30, 24), Vector2(7, 3)],
	[Vector2(8, 27), Vector2(6, 1.6)], [Vector2(26, 27), Vector2(6, 1.6)],
]
const SHRUB_CHANCE := 0.03
const DECORATION_CHANCE := 0.16


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("TreeDoor", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	for center in PLAZA:
		map.add_plaza(center, PLAZA_RADIUS)
	map.add_walkway(ROAD)
	map.settle_paths()
	map.paint_ground()
	_add_trunk(map)
	for prop: Array in PROPS:
		map.keep_in_view(map.add_object(prop[0] + ".tscn", prop[1]).covered_cells())
	for person: Array in PEOPLE:
		map.add_person([person[0], [person[1]], person[2], person[3], person[4]])
		if person[0] != "door_asebi":
			map.root.get_child(-1).set("talk", null)  # rozmowy z Wakaby tu nie pasują; mówią w scence
	map.reserve(Rect2i(PLAZA[0] - PLAZA_RADIUS, PLAZA_RADIUS * 2))
	var south := map.edge_area(Vector2i.DOWN)
	map.add_exit("ExitWakaba", south, WAKABA, WAKABA_ARRIVAL, Vector2i.DOWN, "res://data/dialogues/door3_exit_shut.tres", LICENCE)
	map.plant_south_edge()
	map.fill_thicket(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	map.report_leaks(START, [south] as Array[Rect2i])
	print("Wyjście: ", south)
	map.add_ambience(true)
	_add_scene(map.root, LEAVES)
	StoryNodes.add_node(map.root, "DawnLight", DAWN, {})
	StoryNodes.add_node(map.root, "ChapterEnding", ENDING, {})
	StoryNodes.add_node(map.root, "LeafTrial", TRIAL, {turns = _turns()})
	map.add_hero(START)
	map.save(SCENE_PATH)
	quit()


## Malowany pień, jego kratki (niewidoczne kafelki przeszkód) i drzwi ze światłem.
func _add_trunk(map: HillMapBuilder) -> void:
	var cells: Array = JSON.parse_string(FileAccess.get_file_as_string(CELLS))
	for cell: Array in cells:
		map.block_cell(Vector2i(int(cell[0]), int(cell[1])))
	map.obstacles.self_modulate.a = 0.0
	map.add_floor_picture("PlacePainting", PAINTING, Vector2.ZERO)
	map.add_object(DOOR, DOOR_CELL)


func _turns() -> Array[LeafTurn]:
	var turns: Array[LeafTurn] = []
	for path in TURNS:
		turns.append(load(path))
	return turns


func _add_scene(root: Node2D, path: String) -> void:
	var node := (load(path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	root.add_child(node)
	node.owner = root
