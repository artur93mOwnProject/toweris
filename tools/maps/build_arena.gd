extends SceneTree
## Buduje plac egzaminu za Gildią (scenes/world/arena.tscn): ring na jednym starym korzeniu Hanataki,
## ściętym na płasko (widać słoje), szeroki na walkę w poziomie
## i głęboki na walkę w pionie (BattleFormation), a za płotem widownia. Walki kandydatów dochodzą osobno:
## na OPPONENT nic nie stoi. Wyjście: południe = tylne drzwi sali Gildii (build_guild.gd).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_arena.gd [-- --force], potem
## python3 tools/art/paint_places.py arena, --import i jeszcze raz generator (PlacePainting).

const SCENE_PATH := "res://scenes/world/arena.tscn"
const SIZE := Vector2i(44, 32)
const SEED := 71
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const VILLAGE := "res://scenes/world/objects/village/"
const OBJ := "res://scenes/world/objects/wakaba/"
const GUILD_MAP := "res://scenes/world/guild.tscn"
const GUILD_ARRIVAL := Vector2i(17, 3)  ## tuż przed tylnymi drzwiami (build_guild.gd)

const LABYRINTH := "res://scenes/world/labyrinth_1.tscn"
const LABYRINTH_ARRIVAL := Vector2i(20, 40)  ## przy dolnym wejściu (build_labyrinth_1.gd wypisuje tę kratkę)
const LOCKED_GATE := "res://data/dialogues/dawn_gate_shut.tres"

const TRUNK := [[Vector2(22, -5), Vector2(34, 8)], [Vector2(22, 0), Vector2(7, 6)]]  ## korzeń z bramą schodzi niżej
const GATE_COLUMN := 22
const GATE_ROWS := Vector2i(3, 9)  ## w tych rzędach leży stopa ściany z bramą
const TRUNK_AXES := [[[Vector2(22, 10), Vector2(22, 0), Vector2(22, -20)], 56.0, 50.0]]
const RING_CENTER := Vector2i(22, 16)  ## wierzchołki
const RING_RADIUS := Vector2i(16, 5)
const RING_PICTURE := "res://assets/objects/wakaba/root_ring.png"
const OPPONENT := Vector2i(22, 15)  ## tu stanie przeciwnik; bohater podchodzi z dołu
const ENTRANCE: Array[Vector2i] = [Vector2i(22, 34), Vector2i(22, 27), Vector2i(22, 20)]
const ENTRANCE_WIDTH := 3.0
const NORTH_FENCE := 10  ## rząd płotu; widzowie stoją rząd za nim, tak blisko, żeby było ich widać w walce
const SOUTH_FENCE := 22
const NORTH_FENCES: Array[int] = [11, 14, 17, 20, 26, 29, 32]  ## przerwa pośrodku: droga do bramy labiryntu
const SOUTH_FENCES: Array[int] = [11, 14, 17, 27, 30, 33]
const PROPS := [
	[OBJ + "guild_banner", Vector2i(9, 10)], [OBJ + "guild_banner", Vector2i(34, 10)],
	[OBJ + "guild_banner", Vector2i(19, 22)], [OBJ + "guild_banner", Vector2i(25, 22)],
	[VILLAGE + "bench", Vector2i(4, 13)], [VILLAGE + "bench", Vector2i(4, 19)],
	[VILLAGE + "bench", Vector2i(41, 13)], [VILLAGE + "bench", Vector2i(41, 19)],
	[VILLAGE + "lantern", Vector2i(6, 10)], [VILLAGE + "lantern", Vector2i(37, 10)],
	[VILLAGE + "lantern", Vector2i(7, 24)], [VILLAGE + "lantern", Vector2i(37, 24)],
	[VILLAGE + "barrels", Vector2i(28, 28)], [VILLAGE + "flower_bed", Vector2i(15, 29)],
]
## Widownia: [scena, kratka, spojrzenia, kratki rozmowy przez płot].
const DAWN := "exam_dawn"
const OPEN := "labyrinth_open"
const CROWD := [
	["wakaba_fan_shawl", Vector2i(12, 9), [Vector2i.DOWN], [Vector2i(0, 1)], "", DAWN],
	["wakaba_fan_boy", Vector2i(16, 9), [Vector2i.DOWN, Vector2i.DOWN, Vector2i.RIGHT], [Vector2i(0, 1)], "", DAWN],
	["wakaba_fan_smith", Vector2i(20, 9), [Vector2i.DOWN], [Vector2i(0, 1)], "", DAWN],
	["wakaba_fan_dress", Vector2i(25, 9), [Vector2i.DOWN, Vector2i.LEFT, Vector2i.DOWN], [Vector2i(0, 1)], "", DAWN],
	["wakaba_fan_scribe", Vector2i(30, 9), [Vector2i.DOWN], [Vector2i(0, 1)], "", DAWN],
	["wakaba_fan_braids", Vector2i(12, 23), [Vector2i.UP, Vector2i.UP, Vector2i.RIGHT], [Vector2i(0, -1)], "", DAWN],
	["wakaba_fan_apron", Vector2i(16, 23), [Vector2i.UP], [Vector2i(0, -1)], "", DAWN],
	["wakaba_fan_farmer", Vector2i(31, 23), [Vector2i.UP, Vector2i.LEFT, Vector2i.UP], [Vector2i(0, -1)], "", DAWN],
	["wakaba_fan_maid", Vector2i(4, 16), [Vector2i.RIGHT], [], "", DAWN],  # przy ławkach po bokach
	["wakaba_fan_grandpa", Vector2i(5, 21), [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP], [], "", DAWN],
	["wakaba_fan_aunt", Vector2i(40, 16), [Vector2i.LEFT], [], "", DAWN],
	# Fabuła egzaminu: kto zdał, czeka przy ringu do wieczora; po przerwie pokonany schodzi, a wchodzi czerwony kaptur (MOVES).
	["wakaba_hammer", OPPONENT, [Vector2i.DOWN], [], "ring_open", "candidate_archer_beaten"],
	["arena_red_hood", Vector2i(17, 20), [Vector2i.DOWN, Vector2i.UP], [], "ring_open", DAWN],
	["arena_asebi", Vector2i(27, 20), [Vector2i.UP, Vector2i.LEFT], [], "ring_open", "candidate_archer_beaten"],
	["wakaba_nervous", Vector2i(30, 20), [Vector2i.UP, Vector2i.LEFT], [], "ring_open", "candidate_archer_beaten"],
	["wakaba_torika", Vector2i(14, 20), [Vector2i.UP, Vector2i.RIGHT], [], "ring_open", "candidate_archer_beaten"],
	["wakaba_higan", Vector2i(36, 12), [Vector2i.RIGHT, Vector2i.DOWN], [], "bell_watched", "candidate_archer_beaten"],  # sam, z boku
	["wakaba_fan_tiny", Vector2i(39, 21), [Vector2i.LEFT, Vector2i.UP], [], "", DAWN],
]
## Świt: pary na ringu, strażniczka przy bramie. Asebi czeka na bohatera, reszta wchodzi do labiryntu (SendOff).
const DAWN_PEOPLE := [
	["wakaba_ring_warden", Vector2i(25, 8), [Vector2i.DOWN], [], DAWN, ""],
	["wakaba_sash", Vector2i(15, 12), [Vector2i.UP], [], DAWN, OPEN],
	["wakaba_higan", Vector2i(16, 12), [Vector2i.UP], [], DAWN, OPEN],
	["wakaba_miners_child", Vector2i(27, 12), [Vector2i.UP], [], DAWN, OPEN],
	["wakaba_moss_hood", Vector2i(28, 12), [Vector2i.UP], [], DAWN, OPEN],
	["wakaba_nervous", Vector2i(19, 11), [Vector2i.UP], [], DAWN, OPEN],
	["wakaba_torika", Vector2i(18, 11), [Vector2i.UP], [], DAWN, OPEN],
	["arena_asebi", Vector2i(23, 12), [Vector2i.UP, Vector2i.DOWN], [], DAWN, "labyrinth_entered"],
]
const PAIRS := [["WakabaSash", "WakabaHigan2"], ["WakabaMinersChild", "WakabaMossHood"], ["WakabaTorika2", "WakabaNervous2"]]
const FAREWELLS := ["dawn_pair_higan", "dawn_pair_goro", "dawn_pair_suzu"]
const BY_GATE := Vector2i(-1, 2)  ## Asebi czeka obok bramy
const DAWN_STOP := Vector2i(22, 12)
const GATE_FRIEND := "ArenaAsebi2"
const MOVES := {"WakabaHammer": Vector2i(6, 19), "ArenaRedHood": OPPONENT}  ## nowe miejsca od MOVES_WITH
const MOVES_WITH := "ring_break"
const LINE: Array[String] = ["WakabaHammer", "ArenaRedHood", "WakabaTorika", "WakabaNervous", "ArenaAsebi"]  ## jak w build_guild.gd
const LINE_FRONT := Vector2i(22, 20)
const HERO_STOP := Vector2i(22, 21)
const WOODS := [
	[Vector2(1, 9), Vector2(3, 4)], [Vector2(43, 9), Vector2(3, 4)], [Vector2(0, 17), Vector2(2, 6)], [Vector2(44, 17), Vector2(2, 6)],
	[Vector2(3, 29), Vector2(6, 3)], [Vector2(40, 29), Vector2(6, 3)], [Vector2(13, 32), Vector2(5, 1.6)], [Vector2(31, 32), Vector2(5, 1.6)],
]
const SHRUB_CHANCE := 0.02
const DECORATION_CHANCE := 0.1


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Arena", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_terrain("root", map.blobs(TRUNK, noise))
	map.add_plaza(RING_CENTER, RING_RADIUS)
	map.add_path(ENTRANCE, ENTRANCE_WIDTH)
	var gate := Vector2i(GATE_COLUMN, map.terrain_foot("root", GATE_COLUMN, GATE_ROWS))
	map.add_walkway(Rect2i(gate + Vector2i.DOWN, Vector2i(2, 4)))
	map.settle_paths()
	map.paint_ground()
	PlacePainting.dress(map, "arena", TRUNK_AXES)
	var picture: Vector2 = (load(RING_PICTURE) as Texture2D).get_size()
	map.add_floor_picture("RootRing", RING_PICTURE, (Vector2(RING_CENTER * Grid.TILE_SIZE) - picture / 2.0).round())
	_add_gate(map, gate)
	_add_stands(map)
	map.reserve(Rect2i(RING_CENTER - RING_RADIUS, RING_RADIUS * 2))  # dookoła ringu nic nie rośnie
	var south := map.edge_area(Vector2i.DOWN)
	map.add_exit("ExitGuild", south, GUILD_MAP, GUILD_ARRIVAL, Vector2i.DOWN)
	map.plant_south_edge()
	map.fill_thicket(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var start := MapBuilder.arrival_cell(south, Vector2i.DOWN)
	map.report_leaks(start, [south] as Array[Rect2i])
	print("Przybycie z Gildii: ", start, "; miejsce przeciwnika: ", OPPONENT)
	map.add_ambience(true)
	StoryNodes.add_ring_entrance(map.root, "ring_open", "ring_entered", LINE, LINE_FRONT, HERO_STOP, "ring_entrance")
	StoryNodes.add_place_swap(map.root, MOVES_WITH)
	StoryNodes.add_evening(map.root, "candidate_archer_beaten", DAWN)
	StoryNodes.add_dawn(map.root, DAWN, "labyrinth_entered")
	map.root.get_node(GATE_FRIEND).set("moves_with", OPEN)
	map.root.get_node(GATE_FRIEND).set("moves_to", gate + BY_GATE)
	StoryNodes.add_send_off(map.root, {needs_flag = DAWN, done_flag = OPEN, hero_stop = DAWN_STOP, doorstep = gate + Vector2i.DOWN,
			greeting = "dawn_greeting", pairs = PAIRS, farewells = FAREWELLS,
			partner = GATE_FRIEND, partner_stop = gate + BY_GATE, last_words = "dawn_last", look_up = 48})
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


## Brama do labiryntu w korzeniu: zarośnięta korzeniami, aż strażniczka ją otworzy.
func _add_gate(map: HillMapBuilder, gate: Vector2i) -> void:
	map.open_cell(gate)
	map.keep_in_view(map.add_object("res://scenes/world/objects/world/root_gate_site.tscn", gate).covered_cells())
	map.keep_in_view([gate, gate + Vector2i.DOWN, gate + Vector2i.DOWN * 2] as Array[Vector2i])
	var roots := map.add_object("res://scenes/world/objects/hollow/root_gate.tscn", gate)
	roots.name = "LabyrinthRoots"
	roots.set("calm_flag", OPEN)
	map.add_exit("ExitLabyrinth", Rect2i(gate, Vector2i.ONE), LABYRINTH, LABYRINTH_ARRIVAL, Vector2i.UP, LOCKED_GATE, OPEN)
	print("Brama labiryntu: ", gate)


func _add_stands(map: HillMapBuilder) -> void:
	for x in NORTH_FENCES:
		_add_in_view(map, VILLAGE + "fence", Vector2i(x, NORTH_FENCE))
	for x in SOUTH_FENCES:
		_add_in_view(map, VILLAGE + "fence", Vector2i(x, SOUTH_FENCE))
	for prop: Array in PROPS:
		_add_in_view(map, prop[0], prop[1])
	for person: Array in CROWD + DAWN_PEOPLE:
		map.add_person([person[0], [person[1]], person[2], person[4] if person.size() > 4 else "", person[5] if person.size() > 5 else ""])
		var reach: Array[Vector2i] = []
		reach.assign(person[3])
		var node := map.root.get_child(-1)
		node.set("reach_cells", reach)
		if MOVES.has(String(node.name)):
			node.set("moves_with", MOVES_WITH)
			node.set("moves_to", MOVES[String(node.name)])


## Obiekt, którego drzewa posadzone później nie zasłonią.
func _add_in_view(map: HillMapBuilder, scene: String, cell: Vector2i) -> void:
	map.keep_in_view(map.add_object(scene + ".tscn", cell).covered_cells())
