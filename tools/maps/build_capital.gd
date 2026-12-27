extends SceneTree
## Buduje scenkę w stolicy na koniec dema (scenes/intro/capital.tscn): brukowany plac przed egzaminem, domy, tablica
## zapisów i tłum kandydatów. To obrazek na jeden ekran, nie mapa: nikt po nim nie chodzi klawiszami.
## Tymczasowa grafika (art/TODO.md): bruk i kandydaci z tools/art/make_capital.py.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_capital.gd

const SCENE_PATH := "res://scenes/intro/capital.tscn"
const SCENE_SCRIPT := "res://scripts/intro/capital_scene.gd"
const ACTOR_SCRIPT := "res://scripts/world/scene_actor.gd"
const TILESET := "res://scenes/intro/capital_tileset.tres"
const SIZE := Vector2i(30, 17)
const SEED := 7
const OBJ := "res://scenes/world/objects/village/"
const PAVED := Rect2i(0, 8, 31, 10)  ## wierzchołki bruku
const LANES: Array[Rect2i] = [Rect2i(3, 6, 3, 3), Rect2i(12, 6, 3, 3), Rect2i(21, 6, 3, 3), Rect2i(27, 0, 4, 9)]
const OBJECTS := [
	["house_miners", Vector2i(4, 7)], ["shop", Vector2i(12, 7)], ["house_jeweller", Vector2i(22, 7)],
	["notice_board", Vector2i(17, 9)], ["market_stall", Vector2i(3, 13)], ["flower_bed", Vector2i(26, 14)],
	["lantern", Vector2i(8, 9)], ["lantern", Vector2i(26, 9)],
]
const TREES := [["tree_round", Vector2i(8, 6)], ["tree_young", Vector2i(18, 6)], ["bush_round", Vector2i(16, 7)], ["bush_round", Vector2i(0, 7)]]
## Tłum: [grafika bez kierunku, kratka, kierunek].
const CROWD := [
	["npc_hooded/", Vector2i(21, 11), "west"],  # ta sama kandydatka co w Kohaku
	["candidates/red_hood_", Vector2i(15, 11), "east"],
	["candidates/green_shirt_", Vector2i(18, 11), "north"],
	["candidates/teal_boy_", Vector2i(10, 10), "east"],
	["candidates/blue_bard_", Vector2i(8, 13), "south"],
	["candidates/red_miner_", Vector2i(23, 13), "west"],
	["candidates/violet_shirt_", Vector2i(24, 10), "south"],
	["candidates/blue_hood_", Vector2i(12, 9), "west"],
]
const HERO_STOP := Vector2i(14, 13)
const HIGAN_STOP := Vector2i(16, 13)
const HERO_START := Vector2i(14, 18)
const HIGAN_START := Vector2i(16, 10)  ## w tłumie pod tablicą
const VIEW_CENTER := Vector2(240, 135)


func _initialize() -> void:
	var map := WangMapBuilder.new("Capital", SIZE, SEED)
	for area in [PAVED] + LANES:
		map.add_walkway(area)
	map.paint_ground()
	map.ground.tile_set = load(TILESET)
	for entry: Array in OBJECTS:
		map.add_object(OBJ + (entry[0] as String) + ".tscn", entry[1])
	for tree: Array in TREES:
		map.add_object(WangMapBuilder.NATURE_DIR + (tree[0] as String) + ".tscn", tree[1])
	for person: Array in CROWD:
		_add_person(map.root, person)
	_add_actor(map.root, "Hero", "res://data/sprites/hero_frames.tres", HERO_START, Vector2i.UP)
	_add_actor(map.root, "Higan", "res://data/sprites/higan_2_frames.tres", HIGAN_START, Vector2i.DOWN)
	map.add_ambience(true)
	var camera := Camera2D.new()
	camera.name = "Camera"
	camera.position = VIEW_CENTER
	_adopt(map.root, camera)
	map.root.set_script(load(SCENE_SCRIPT))
	map.root.set("hero_stop", Grid.to_position(HERO_STOP))
	map.root.set("higan_stop", Grid.to_position(HIGAN_STOP))
	map.save(SCENE_PATH)
	quit()


func _add_person(root: Node2D, person: Array) -> void:
	var node := Node2D.new()
	node.name = "Candidate"
	node.position = Grid.to_position(person[1])
	_adopt(root, node)
	_dress(root, node, load("res://assets/sprites/%s%s.png" % [person[0], person[2]]))


func _add_actor(root: Node2D, actor_name: String, frames: String, cell: Vector2i, facing: Vector2i) -> void:
	var actor := Node2D.new()
	actor.set_script(load(ACTOR_SCRIPT))
	actor.name = actor_name
	actor.position = Grid.to_position(cell)
	actor.set("frames", load(frames))
	_adopt(root, actor)
	_dress(root, actor, (load(frames) as SpriteFrames).get_frame_texture("idle_north" if facing == Vector2i.UP else "idle_south", 0))


## Cień i grafika jak w scenach mieszkańców (scenes/world/npcs/).
func _dress(root: Node2D, node: Node2D, texture: Texture2D) -> void:
	var shadow := DropShadow.new()
	shadow.name = "Shadow"
	shadow.position = Vector2(0, 6)
	shadow.size = Vector2i(20, 6)
	node.add_child(shadow)
	shadow.owner = root
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = texture
	sprite.offset = Vector2(0, -12)
	node.add_child(sprite)
	sprite.owner = root


func _adopt(root: Node2D, node: Node) -> void:
	root.add_child(node, true)
	node.owner = root
