class_name CaveLevel
extends HollowMapBuilder
## Poziom sztolni z zagadką: wspólne kroki generatorów (komory, tunele, korzenie, latarnie, lustra, zastawki, woda, potwory).
## Korzenie i woda same mierzą szerokość korytarza, więc zawsze zamykają go od ściany do ściany.

const NOISE_FREQUENCY := 0.16
const OVERSCAN := 6
const TUNNEL_WIDTH := 6.0
const TRAIL_WIDTH := 2.0
const SHROOM_CHANCE := 0.04
const OBJ := "res://scenes/world/objects/"
const MONSTER := "res://scenes/monsters/%s.tscn"
const AMBIENCE := "res://scenes/world/ambience/hollow_ambience.tscn"

var _rows: PackedStringArray


func _init(map_name: String, map_size: Vector2i, seed_value: int, rooms: Array, tunnels: Array) -> void:
	super(map_name, map_size, seed_value)
	overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = NOISE_FREQUENCY
	carve(rooms, tunnels, TUNNEL_WIDTH, noise)
	for points: Array in tunnels:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		add_path(typed, TRAIL_WIDTH)
	settle_paths()
	paint_ground()
	_rows = cell_rows()


func is_floor(c: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size).has_point(c) and _rows[c.y][c.x] != "#"


## Najwyższa kratka podłogi nad `c` (tam stoi drabina, a nad nią jest ściana).
func top_floor(c: Vector2i) -> Vector2i:
	assert(is_floor(c), "%s to ściana" % c)
	while is_floor(c + Vector2i.UP):
		c += Vector2i.UP
	return c


## Pasek podłogi przez `c` w kierunku `along` (RIGHT albo DOWN), od ściany do ściany.
func span(c: Vector2i, along: Vector2i) -> Rect2i:
	assert(is_floor(c), "%s to ściana" % c)
	var from := c
	var to := c
	while is_floor(from - along):
		from -= along
	while is_floor(to + along):
		to += along
	return Rect2i(from, to - from + Vector2i.ONE)


func place(scene: String, node_name: String, c: Vector2i, values := {}) -> MapObject:
	var node := add_object(OBJ + scene + ".tscn", c)
	node.name = node_name
	for key: String in values:
		node.set(key, values[key])
	return node


## Korzenie w poprzek korytarza; `along` = kierunek, w którym zagradzają.
func add_gate(node_name: String, c: Vector2i, along: Vector2i) -> void:
	var area := span(c, along)
	place("hollow/root_gate", node_name, area.position, {"footprint": Rect2i(Vector2i.ZERO, area.size)})
	reserve(area)
	print("  ", node_name, " ", area)


## Woda w korytarzu między `from` i `to` (kratki środka korytarza), szeroka od ściany do ściany.
func add_channel(node_name: String, from: Vector2i, to: Vector2i, flag: String, when_set: bool) -> void:
	var along := (to - from).sign()
	var across := Vector2i(absi(along.y), absi(along.x))
	var area := span(from, across)
	var at := from
	while at != to:
		at += along
		area = area.merge(span(at, across))
	add_flood(node_name, area, flag, when_set)


func add_flood(node_name: String, area: Rect2i, flag: String, when_set: bool) -> void:
	place("hollow/flood_zone", node_name, area.position,
			{"footprint": Rect2i(Vector2i.ZERO, area.size), "lever_flag": flag, "flooded_when_set": when_set})
	floods.append(area)
	reserve(area)
	print("  ", node_name, " ", area)


## Iskry przy bohaterze, promienie i kamera pokazująca dalekie zmiany.
func add_puzzle_views() -> void:
	for view: Array in [["SparkOrbit", Node2D, "spark_orbit"], ["BeamView", Node2D, "beam_view"], ["FarView", Node, "far_view"]]:
		var node: Node = view[1].new()
		node.name = view[0]
		node.set_script(load("res://scripts/puzzles/%s.gd" % view[2]))
		root.add_child(node)
		node.owner = root


## `entries`: [scena, nazwa, kratka, towarzysze].
func add_monsters(entries: Array) -> void:
	for entry: Array in entries:
		assert(is_floor(entry[2]), "%s stoi w ścianie" % entry[1])
		var monster := add_monster(MONSTER % entry[0], entry[1], entry[2])
		var friends: Array[PackedScene] = []
		for friend: String in entry[3]:
			friends.append(load(MONSTER % friend))
		monster.set("companions", friends)
		reserve(Rect2i(entry[2], Vector2i.ONE))


## Drabina albo szyb: jedna kratka przejścia z grafiką `scene`.
func add_hole(scene: String, node_name: String, c: Vector2i, target: String, spawn: Vector2i) -> void:
	add_bridge_sprite_at(OBJ + scene + ".tscn", c)
	add_exit(node_name, Rect2i(c, Vector2i.ONE), target, spawn, Vector2i.DOWN)
	reserve(Rect2i(c - Vector2i.ONE, Vector2i.ONE * 3))


func add_lift(c: Vector2i, target: String, spawn: Vector2i, locked: String) -> void:
	add_checked(OBJ + "hollow/mine_lift.tscn", c)
	add_exit("ExitLift", Rect2i(c, Vector2i.ONE), target, spawn, Vector2i.DOWN, locked, "old_boar_defeated")
	reserve(Rect2i(c + Vector2i(-1, 1), Vector2i(3, 1)))


## Grzybki, światło, obraz i zapis; bohater staje na `start`.
func finish(map_name: String, start: Vector2i) -> void:
	scatter(OBJ + "hollow/glow_shroom.tscn", SHROOM_CHANCE)
	report_leaks(start, [])
	var ambience: Node = (load(AMBIENCE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	root.add_child(ambience)
	ambience.owner = root
	CavePainting.dress(self, map_name)
	add_hero(start)
	save("res://scenes/world/%s.tscn" % map_name)
