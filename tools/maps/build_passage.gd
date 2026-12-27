extends SceneTree
## Buduje przejście wewnątrz korzenia (scenes/world/passage.tscn) na drodze z Kohaku do stolicy. Tunel jest łukiem:
## wchodzi się lewym wylotem od strony Kohaku, a wychodzi prawym, do obozu kandydatów po drugiej stronie (build_camp.gd).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_passage.gd [-- --force]

const SCENE_PATH := "res://scenes/world/passage.tscn"
const SIZE := Vector2i(36, 24)
const SEED := 31
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 6
const KOHAKU := "res://scenes/world/kohaku.tscn"
const KOHAKU_ARRIVAL := Vector2i(54, 23)  ## na wschodniej drodze miasteczka (build_kohaku.gd wypisuje tę kratkę)
const CAMP := "res://scenes/world/camp.tscn"
const CAMP_ARRIVAL := Vector2i(9, 10)  ## pod bramą w korzeniu (build_camp.gd wypisuje tę kratkę)

const WEST_X := 8
const EAST_X := 27
const ROOMS := [[Vector2(18, 10), Vector2(8, 4)]]  # komora na szczycie łuku
const TUNNELS := [
	[Vector2i(WEST_X, 30), Vector2i(WEST_X, 15), Vector2i(12, 11), Vector2i(18, 10)],
	[Vector2i(18, 10), Vector2i(24, 11), Vector2i(EAST_X, 15), Vector2i(EAST_X, 30)],
]
const TUNNEL_WIDTH := 5.0
const TRAIL_WIDTH := 2.0

const OBJ := "res://scenes/world/objects/"
const SHROOM := OBJ + "hollow/glow_shroom.tscn"
const GLOW := OBJ + "hollow/lantern_glow.tscn"
const AMBIENCE := "res://scenes/world/ambience/hollow_ambience.tscn"
const LANTERNS: Array[Vector2i] = [Vector2i(9, 16), Vector2i(15, 8), Vector2i(21, 8), Vector2i(25, 16)]
## Lampy ramieniem w prawo: z lewej mają ścianę, na którą by zachodziły.
const LANTERNS_RIGHT: Array[Vector2i] = [Vector2i(25, 16)]
const PROPS := [["village/bench", Vector2i(18, 7)]]
const SHROOM_CHANCE := 0.05


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HollowMapBuilder.new("Passage", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.carve(ROOMS, TUNNELS, TUNNEL_WIDTH, noise)
	for points: Array in TUNNELS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, TRAIL_WIDTH)
	map.settle_paths()
	map.paint_ground()
	var half := SIZE.x / 2
	var west := map.open_edge(Vector2i.DOWN, Rect2i(0, 0, half, SIZE.y))
	var east := map.open_edge(Vector2i.DOWN, Rect2i(half, 0, half, SIZE.y))
	var start := MapBuilder.arrival_cell(west, Vector2i.DOWN)
	map.add_exit("ExitKohaku", west, KOHAKU, KOHAKU_ARRIVAL, Vector2i.LEFT)
	map.add_exit("ExitCamp", east, CAMP, CAMP_ARRIVAL, Vector2i.DOWN)
	for cell in LANTERNS:
		map.add_checked(OBJ + ("village/lantern_right.tscn" if cell in LANTERNS_RIGHT else "village/lantern.tscn"), cell)
		map.add_bridge_sprite_at(GLOW, cell)
	for prop: Array in PROPS:
		map.add_checked(OBJ + (prop[0] as String) + ".tscn", prop[1])
	map.scatter(SHROOM, SHROOM_CHANCE)
	print("Przybycie z Kohaku: ", start, "; przybycie z obozu: ", MapBuilder.arrival_cell(east, Vector2i.DOWN))
	map.report_leaks(start, [west, east] as Array[Rect2i])
	var ambience: Node = (load(AMBIENCE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	map.root.add_child(ambience)
	ambience.owner = map.root
	CavePainting.dress(map, "passage")
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()
