extends SceneTree
## Buduje salę Gildii Cruxerów (scenes/world/guild.tscn) z obrazu assets/rooms/guild/ (tools/art/make_guild_room.py):
## na środku dzwon z drewna Hanataki (część 1 egzaminu), po lewej lada z urzędnikiem. Drzwi południowe = Wakaba
## (build_wakaba.gd), łukowe drzwi w tylnej ścianie = plac egzaminu za budynkiem (build_arena.gd).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_guild.gd

const SCENE_PATH := "res://scenes/world/guild.tscn"
const DIR := "res://assets/rooms/guild"
const TILESET := "res://scenes/world/guild_tileset.tres"
const TALKS := "res://data/talks/%s.tres"
const NPC := "res://scenes/world/npcs/%s.tscn"
const OBJ := "res://scenes/world/objects/wakaba/%s.tscn"

const WAKABA_MAP := "res://scenes/world/wakaba.tscn"
const WAKABA_ARRIVAL := Vector2i(34, 18)  ## przed drzwiami Gildii
const ARENA_MAP := "res://scenes/world/arena.tscn"
const ARENA_ARRIVAL := Vector2i(22, 30)  ## przy południowym wejściu na plac (build_arena.gd wypisuje tę kratkę)

const FRONT_DOOR := Rect2i(11, 15, 2, 1)
const BACK_DOOR := Rect2i(17, 2, 2, 1)
const ARRIVAL := Vector2i(11, 14)
const WALKABLE_PX: Array[Rect2i] = [Rect2i(16, 48, 352, 192), Rect2i(176, 240, 32, 16), Rect2i(272, 32, 32, 16)]
const BELL := Vector2i(11, 10)
const HERO_SCORE := 110
const ANSWER_TIME := 2.8  ## tyle widać dzwon, który odezwał się sam, zanim ruszy rozmowa
const TRIAL := "res://scripts/world/bell/bell_trial.gd"
const TURNS := "res://data/bell/%s.tres"
const TURN_ORDER: Array[String] = ["axeman", "hammer", "lutist", "suzu", "red_hood", "torika", "higan", "asebi"]  ## kto po kim uderza
const FOOTPRINTS := {
	"counter": Rect2i(3, 5, 5, 2), "bookshelf_left": Rect2i(1, 3, 2, 2), "bookshelf_right": Rect2i(3, 3, 2, 2),
	"plant_left": Rect2i(1, 12, 2, 3), "plant_right": Rect2i(21, 12, 2, 3), "round_table": Rect2i(20, 8, 3, 2),
}
const PIECE_TALKS := {"bookshelf_left": "guild_shelf", "bookshelf_right": "guild_shelf", "round_table": "guild_table"}
const BANNERS: Array[Vector2i] = [Vector2i(9, 3), Vector2i(14, 3)]
const CLERK := ["wakaba_clerk", Vector2i(5, 4)]  ## za ladą, rozmowa przez blat
## Wyjście na plac: kto po kim staje w rzędzie przed tylnymi drzwiami (LineUp), za nimi bohater.
const LINE: Array[String] = ["WakabaHammer", "WakabaRedHood", "WakabaTorika", "WakabaNervous", "GuildAsebi"]
const DOOR_PICTURE := "res://assets/objects/wakaba/arena_door%s.png"
const DOOR_AT := Vector2(271, 12)  ## lewy górny róg drzwi na obrazie sali (make_guild_room.py)
## Postacie: [scena, kratka, spojrzenia, jest od flagi, znika od flagi].
const PEOPLE := [
	["guild_asebi", Vector2i(15, 8), [Vector2i.LEFT, Vector2i.DOWN], "queue_moved", "ring_open"],
	["wakaba_nervous", Vector2i(8, 12), [Vector2i.RIGHT, Vector2i.UP], "queue_moved", "ring_open"],
	["wakaba_hammer", Vector2i(17, 13), [Vector2i.LEFT, Vector2i.UP], "queue_moved", "ring_open"],
	["wakaba_torika", Vector2i(15, 5), [Vector2i.DOWN, Vector2i.LEFT], "queue_moved", "ring_open"],
	["wakaba_higan", Vector2i(18, 7), [Vector2i.LEFT, Vector2i.DOWN], "queue_moved", "bell_watched"],
	["wakaba_axeman", Vector2i(14, 13), [Vector2i.UP, Vector2i.LEFT], "queue_moved", "bell_watched"],
	["wakaba_lutist", Vector2i(5, 11), [Vector2i.RIGHT, Vector2i.UP], "queue_moved", "bell_watched"],
	["wakaba_ring_warden", Vector2i(20, 4), [Vector2i.DOWN, Vector2i.LEFT], "", "exam_dawn"],
	["wakaba_straw_hat", Vector2i(7, 10), [Vector2i.RIGHT], "", ""],
	["wakaba_red_hood", Vector2i(17, 11), [Vector2i.LEFT, Vector2i.LEFT, Vector2i.DOWN], "", "ring_open"],
]


func _initialize() -> void:
	PaintedRoomBuilder.save_tileset(DIR, TILESET)
	var map := MapBuilder.new("Guild", PaintedRoomBuilder.map_size(DIR), 1, TILESET)
	var room := PaintedRoomBuilder.new(map, DIR)
	room.paint(WALKABLE_PX)
	var talks := {}
	for piece: String in PIECE_TALKS:
		talks[piece] = load(TALKS % PIECE_TALKS[piece])
	room.add_pieces(FOOTPRINTS, talks)
	map.add_object(OBJ % "hanataka_bell", BELL)
	for cell in BANNERS:
		map.add_object(OBJ % "guild_banner", cell)
	map.add_object(NPC % CLERK[0], CLERK[1])
	_add_back_door(map.root)
	for person: Array in PEOPLE:
		var looks: Array[Vector2i] = []
		looks.assign(person[2])
		var node := map.add_object(NPC % person[0], person[1])
		node.set("looks", looks)
		node.set("appears_with", person[3])
		node.set("leaves_with", person[4])
	StoryNodes.add_walk_away(map.root, BELL, "bell_answers", "bell_answer", "bell_struck", "bell_rang", ANSWER_TIME)
	_add_bell_trial(map.root)
	StoryNodes.add_line_up(map.root, "ring_open", LINE, BACK_DOOR.position + Vector2i(0, 2), "ExitArena", "line_up", "door_open")
	map.add_exit("ExitWakaba", FRONT_DOOR, WAKABA_MAP, WAKABA_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitArena", BACK_DOOR, ARENA_MAP, ARENA_ARRIVAL, Vector2i.UP, "res://data/dialogues/arena_closed.tres", "ring_open")
	map.add_hero(ARRIVAL)
	map.save(SCENE_PATH)
	quit()


func _add_back_door(root: Node2D) -> void:
	var door := Sprite2D.new()
	door.name = "ArenaDoor"
	door.set_script(load("res://scripts/world/door.gd"))
	door.centered = false
	door.position = Grid.to_position(BACK_DOOR.position)
	door.offset = DOOR_AT - door.position
	door.texture = load(DOOR_PICTURE % "")
	door.set("open_texture", load(DOOR_PICTURE % "_open"))
	door.set("width", BACK_DOOR.size.x)
	root.add_child(door)
	door.owner = root


## Próba dzwonu: kandydaci w kolejności TURN_ORDER, potem bohater.
func _add_bell_trial(root: Node2D) -> void:
	var trial := Node.new()
	trial.name = "BellTrial"
	trial.set_script(load(TRIAL))
	var turns: Array[BellTurn] = []
	for who in TURN_ORDER:
		turns.append(load(TURNS % who))
	trial.set("turns", turns)
	trial.set("strike_cell", BELL + Vector2i.DOWN)
	trial.set("watch_flag", "bell_watched")
	trial.set("strike_flag", "bell_struck")
	trial.set("silent_dialogue", load("res://data/dialogues/bell_silence.tres"))
	trial.set("hero_score", HERO_SCORE)
	trial.set("arena_door", BACK_DOOR.position + Vector2i.DOWN)
	trial.set("front_door", FRONT_DOOR.position + Vector2i.UP)
	root.add_child(trial)
	trial.owner = root
