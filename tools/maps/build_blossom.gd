extends SceneTree
## Buduje Kwitnące Wzgórze (scenes/world/blossom.tscn), nieobowiązkowe i spokojne miejsce na mapie świata: wielkie różowe
## drzewo ze znakami rodziców na pniu i ławka do odpoczynku. Bez walk. Wyjście: południe = mapa świata.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_blossom.gd [-- --force], potem
## python3 tools/art/paint_places.py blossom, --import i jeszcze raz generator (PlacePainting).

const SCENE_PATH := "res://scenes/world/blossom.tscn"
const SIZE := Vector2i(30, 22)
const SEED := 29
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const OBJ := "res://scenes/world/objects/"
const PETALS := "res://assets/objects/blossom/fallen_petals.png"
const WORLD_MAP := "res://scenes/world/world.tscn"
const WORLD_ARRIVAL := Vector2i(50, 79)  # pod drzewem na mapie świata (BLOSSOM_DOOR w build_world.gd)

const TREE := Vector2i(16, 11)
const BENCH := Vector2i(11, 12)
const PATH: Array[Vector2i] = [Vector2i(15, 24), Vector2i(14, 18), Vector2i(15, 14)]
const PATH_WIDTH := 2.0
## Półki skalne dookoła szczytu, otwartego na południe: [środek, półosie].
const HILLS := [
	[[Vector2(15, -1), Vector2(20, 5)], [Vector2(-1, 8), Vector2(5, 9)], [Vector2(31, 8), Vector2(5, 9)]],
	[[Vector2(4, -2), Vector2(8, 5)], [Vector2(27, -2), Vector2(8, 5)]],
]
const MEADOW := Rect2i(6, 6, 19, 14)
const WOODS := [[Vector2(3, 21), Vector2(5, 3)], [Vector2(27, 21), Vector2(5, 3)]]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Blossom", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_path(PATH, PATH_WIDTH)
	map.settle_paths()
	map.keep_clear(MEADOW)
	map.add_hills(map.tiers(HILLS, noise))
	map.paint_ground()
	map.add_object(OBJ + "blossom/blossom_oak.tscn", TREE)
	map.add_object(OBJ + "blossom/blossom_bench.tscn", BENCH)
	map.reserve(Rect2i(TREE - Vector2i(4, 3), Vector2i(8, 6)))  # widok na pień i znaki
	map.reserve(Rect2i(BENCH - Vector2i(2, 1), Vector2i(4, 3)))
	map.fill_woods(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.hang_vines(0.25)
	PlacePainting.dress(map, "blossom")
	_scatter_petals(map)
	map.plant_shelves(0.25)
	map.scatter_shrubs(0.02)
	map.scatter_decorations(0.14)
	var south := map.edge_area(Vector2i.DOWN)
	map.add_exit("ExitWorld", south, WORLD_MAP, WORLD_ARRIVAL, Vector2i.DOWN)
	var start := MapBuilder.arrival_cell(south, Vector2i.DOWN)
	map.report_leaks(start, [south] as Array[Rect2i])
	print("Przybycie z mapy świata: ", start, " (obszar ", south, ")")
	map.add_ambience(true)
	map.add_intro("res://data/dialogues/blossom_intro.tres", "blossom_seen")
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


## Płatki leżą na trawie pod koroną, więc są pod wszystkimi postaciami.
func _scatter_petals(map: HillMapBuilder) -> void:
	var petals := Sprite2D.new()
	petals.name = "FallenPetals"
	petals.texture = load(PETALS)
	petals.position = Grid.to_position(TREE) + Vector2(-14, 0)
	map.root.add_child(petals)
	map.root.move_child(petals, map.root.get_node("PlacePainting").get_index() + 1 if map.root.has_node("PlacePainting") else map.obstacles.get_index() + 1)
	petals.owner = map.root
