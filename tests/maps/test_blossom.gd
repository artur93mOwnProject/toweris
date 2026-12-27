extends TestCase
## Kwitnące Wzgórze: dojście z mapy świata i z powrotem, znaki rodziców, ławka i rozmowa z mamą, która niczego nie blokuje.

const WORLD := "res://scenes/world/world.tscn"
const BLOSSOM := "res://scenes/world/blossom.tscn"
const MARK: Talk = preload("res://data/talks/blossom_mark.tres")
const BENCH: Talk = preload("res://data/talks/blossom_bench.tres")
const MOM: Talk = preload("res://data/talks/mom.tres")

var _flags := {}


func before_each() -> void:
	_flags = {}


func test_way_there_and_back() -> void:
	var world := (load(WORLD) as PackedScene).instantiate()
	var hill := (load(BLOSSOM) as PackedScene).instantiate()
	var there := world.get_node("ExitBlossom") as MapExit
	var back := hill.get_node("ExitWorld") as MapExit
	assert_eq(there.target_map, BLOSSOM)
	assert_eq(there.spawn_cell, MapCollision.new(hill).hero_cell)
	var door := Grid.to_cell(there.position)
	assert_eq(back.spawn_cell, door + Vector2i.DOWN)
	var collision := MapCollision.new(world)
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
	assert_true(reach.has(door) and reach.has(back.spawn_cell), "droga z wioski dochodzi do drzewa")
	world.free()
	hill.free()


func test_tree_and_bench_can_be_reached() -> void:
	var hill := (load(BLOSSOM) as PackedScene).instantiate()
	var collision := MapCollision.new(hill)
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
	for node_name: String in ["BlossomOak", "BlossomBench"]:
		var cell := Grid.to_cell((hill.get_node(node_name) as Node2D).position)
		assert_true(reach.has(cell + Vector2i.DOWN), node_name)
	assert_false(hill.get_children().any(func(node: Node) -> bool: return node is Monster), "spokojne miejsce")
	hill.free()


func test_mark_tells_the_whole_story_once() -> void:
	var first := _pick(MARK)
	assert_eq(first.sets_flag, "blossom_mark_seen")
	_flags[first.sets_flag] = true
	assert_true(_pick(MARK).dialogue.lines.size() < first.dialogue.lines.size())
	assert_true(_pick(BENCH).rests)


func test_mom_hears_about_the_tree_once_and_quests_come_first() -> void:
	for flag: String in ["quest_firewood", "firewood_collected", "king_slime_defeated", "prologue_done", "washed_up"]:
		_flags[flag] = true
	_flags["blossom_mark_seen"] = true
	assert_eq(_pick(MOM).sets_flag, "sent_to_shop", "śniadanie i zadanie mają pierwszeństwo")
	_flags["sent_to_shop"] = true
	var rule := _pick(MOM)
	assert_eq(rule.sets_flag, "blossom_told_mom")
	assert_eq(rule.marker, TalkRule.Marker.NONE, "nie przejmuje celu")
	_flags["blossom_told_mom"] = true
	assert_true(_pick(MOM).sets_flag != "blossom_told_mom")


func test_every_line_is_translated() -> void:
	var dialogues: Array[Dialogue] = [load("res://data/dialogues/blossom_intro.tres"), load("res://data/dialogues/mom_blossom.tres")]
	for talk: Talk in [MARK, BENCH]:
		for rule in talk.rules:
			dialogues.append(rule.dialogue)
	for dialogue in dialogues:
		for line in dialogue.lines:
			assert_translated(line.text, "wzgórze")
	assert_translated("MAP_BLOSSOM", "nazwa miejsca")


func _pick(talk: Talk) -> TalkRule:
	return talk.pick(TalkContext.new(func(flag: String) -> bool: return _flags.has(flag)))
