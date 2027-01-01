class_name StoryNodes
extends RefCounted
## Węzły fabuły dokładane do budowanej mapy: dialog po wejściu (SceneIntro), wieczór (EveningLight)
## i zdarzenie za plecami bohatera (WalkAwayMoment).

const INTRO := "res://scripts/world/scene_intro.gd"
const EVENING := "res://scripts/world/evening_light.gd"
const WALK_AWAY := "res://scripts/world/walk_away_moment.gd"
const LINE_UP := "res://scripts/world/ring/line_up.gd"
const RING_ENTRANCE := "res://scripts/world/ring/ring_entrance.gd"
const PLACE_SWAP := "res://scripts/world/ring/place_swap.gd"
const LOST_FRIEND := "res://scripts/world/maze/lost_friend.gd"
const APPROACH := "res://scripts/world/maze/approach_moment.gd"
const ROAD_MEETING := "res://scripts/world/road_meeting.gd"
const DUO_MOMENT := "res://scripts/world/maze/duo_moment.gd"
const SEND_OFF := "res://scripts/world/maze/send_off.gd"
const DAWN := Color(1.0, 0.86, 0.8)  ## światło świtu
const DIALOGUE := "res://data/dialogues/%s.tres"


static func add_intro(root: Node2D, dialogue: String, once_flag: String, needs_flag := "") -> void:
	_add(root, once_flag.to_pascal_case() + "Intro", INTRO, {dialogue = load(DIALOGUE % dialogue), once_flag = once_flag, needs_flag = needs_flag})


static func add_evening(root: Node2D, from_flag: String, until_flag := "") -> void:
	_add(root, "EveningLight", EVENING, {from_flag = from_flag, until_flag = until_flag})


static func add_dawn(root: Node2D, from_flag: String, until_flag: String) -> void:
	_add(root, "DawnLight", EVENING, {from_flag = from_flag, until_flag = until_flag, tint = DAWN, hides_sun = false})


static func add_walk_away(root: Node2D, spot: Vector2i, dialogue: String, sound: String, needs_flag: String, sets_flag: String, lead_time := 0.0) -> void:
	_add(root, sets_flag.to_pascal_case(), WALK_AWAY,
			{spot = spot, dialogue = load(DIALOGUE % dialogue), sound = sound, needs_flag = needs_flag, sets_flag = sets_flag, lead_time = lead_time})


## Spotkanie na trakcie (RoadMeeting). `values`: pola węzła, w których dialogi są podane nazwą pliku.
static func add_road_meeting(root: Node2D, values: Dictionary) -> void:
	var ready := values.duplicate()
	for key: String in ["dialogue", "meeting", "vein", "farewell"]:
		ready[key] = load(DIALOGUE % values[key])
	_add(root, "RoadMeeting", ROAD_MEETING, ready)


## Wspólne wyjście w rzędzie (LineUp) i wejście w tym samym rzędzie na następną mapę (RingEntrance).
static func add_line_up(root: Node2D, flag: String, line: Array[String], front: Vector2i, exit_name: String, call: String, go: String) -> void:
	_add(root, "LineUp", LINE_UP, {flag = flag, line = line, front = front, exit_name = exit_name,
			call_dialogue = load(DIALOGUE % call), go_dialogue = load(DIALOGUE % go)})


static func add_ring_entrance(root: Node2D, needs_flag: String, done_flag: String, line: Array[String], front: Vector2i, hero_stop: Vector2i, dialogue: String) -> void:
	_add(root, "RingEntrance", RING_ENTRANCE, {needs_flag = needs_flag, done_flag = done_flag, line = line, front = front,
			hero_stop = hero_stop, dialogue = load(DIALOGUE % dialogue)})


static func add_place_swap(root: Node2D, flag: String) -> void:
	_add(root, "PlaceSwap", PLACE_SWAP, {flag = flag})


## Świt przed labiryntem (SendOff). `values`: pola węzła, w których dialogi są podane nazwą pliku.
static func add_send_off(root: Node2D, values: Dictionary) -> void:
	var ready := values.duplicate()
	for key: String in ["greeting", "last_words"]:
		ready[key] = load(DIALOGUE % values[key])
	var farewells: Array[Dialogue] = []
	for words: String in values.farewells:
		farewells.append(load(DIALOGUE % words))
	ready.farewells = farewells
	var pairs: Array[PackedStringArray] = []
	for pair: Array in values.pairs:
		pairs.append(PackedStringArray(pair))
	ready.pairs = pairs
	_add(root, "SendOff", SEND_OFF, ready)


## Zniknięcie Suzu (LostFriend). `values`: pola węzła, w których dialogi są podane nazwą pliku.
static func add_lost_friend(root: Node2D, values: Dictionary) -> void:
	var ready := values.duplicate()
	for key: String in ["calling", "finding", "goodbye", "after"]:
		ready[key] = load(DIALOGUE % values[key])
	_add(root, "LostFriend", LOST_FRIEND, ready)


static func add_approach(root: Node2D, spot: Vector2i, distance: int, dialogue: String, sound: String, needs_flag: String, sets_flag: String) -> void:
	_add(root, sets_flag.to_pascal_case(), APPROACH,
			{spot = spot, distance = distance, dialogue = load(DIALOGUE % dialogue), sound = sound, needs_flag = needs_flag, sets_flag = sets_flag})


static func add_duo_moment(root: Node2D, flag: String) -> void:
	_add(root, "DuoMoment", DUO_MOMENT, {flag = flag})


## Dowolny węzeł ze skryptem `script` i wartościami jego pól.
static func add_node(root: Node2D, node_name: String, script: String, values: Dictionary) -> void:
	_add(root, node_name, script, values)


static func _add(root: Node2D, node_name: String, script: String, values: Dictionary) -> void:
	var node := Node.new()
	node.name = node_name
	node.set_script(load(script))
	for key: String in values:
		node.set(key, values[key])
	root.add_child(node)
	node.owner = root
