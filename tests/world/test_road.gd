extends TestCase
## Trakt do Wakaby: droga przez mapę, spotkanie z Higanem i cel na mapie.

const ROAD := "res://scenes/world/road.tscn"
const CAMP := "res://scenes/world/camp.tscn"
const TEA: Talk = preload("res://data/talks/road_tea_woman.tres")
const BENCH: Talk = preload("res://data/talks/road_bench.tres")

var _flags := {}


func before_each() -> void:
	_flags = {}
	for flag: String in (load("res://data/dev_starts/road.tres") as DevStart).flags:
		_flags[flag] = true


func test_meeting_cannot_be_walked_around() -> void:
	var map := (load(ROAD) as PackedScene).instantiate()
	var meeting := map.get_node("RoadMeeting") as RoadMeeting
	var exit := map.get_node("ExitCapital") as MapExit
	var collision := MapCollision.new(map)
	var west_of_line := func(c: Vector2i) -> bool: return collision.is_walkable(c) and c.x < meeting.spot.x
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, west_of_line)
	assert_false(reach.has(Grid.to_cell(exit.position)), "do stolicy nie dojdzie się bez przejścia przez linię spotkania")
	for c: Vector2i in [meeting.entry, meeting.way_out]:
		assert_true(collision.is_walkable(c), "droga Higana: %s" % c)
	assert_false(StrollPlan.find_path(meeting.entry, meeting.way_out, collision.is_walkable).is_empty())
	map.free()


func test_meeting_plays_once() -> void:
	var map := (load(ROAD) as PackedScene).instantiate()
	var meeting := map.get_node("RoadMeeting") as RoadMeeting
	assert_eq(meeting.sets_flag, "higan_met_road")
	assert_false(meeting.is_due(Vector2i(meeting.spot.x - 1, 15), _has))
	assert_true(meeting.is_due(Vector2i(meeting.spot.x, 10), _has), "także poza drogą")
	_flags["higan_met_road"] = true
	assert_false(meeting.is_due(Vector2i(meeting.spot.x + 3, 15), _has))
	for dialogue: Dialogue in [meeting.dialogue, meeting.meeting, meeting.vein, meeting.farewell]:
		for line in dialogue.lines:
			assert_translated(line.text, "scenka")
	map.free()


func test_goal_points_east_not_back_to_camp() -> void:
	var goals := GoalFinder.find(ROAD, MapAtlas.info, TalkContext.new(_has))
	assert_eq(goals.size(), 1)
	var map := (load(ROAD) as PackedScene).instantiate()
	assert_eq(goals[0].cells.position, Grid.to_cell((map.get_node("RoadSignEast") as Node2D).position))
	map.free()
	var from_camp := GoalFinder.find(CAMP, MapAtlas.info, TalkContext.new(_has))
	assert_eq(from_camp.size(), 1, "w obozie cel zostaje przy drogowskazie")


func test_tea_woman_remembers_the_scarf_first() -> void:
	var story := _pick(TEA)
	assert_eq(story.sets_flag, "road_tea_told")
	assert_true(story.trader != null, "po opowieści można kupować")
	_flags["road_tea_told"] = true
	assert_eq(_pick(TEA).sets_flag, "", "potem zwykła herbata")
	_flags["road_stash_taken"] = true
	assert_eq(_pick(TEA).sets_flag, "road_lamp_told", "echo schowka latarnika")
	assert_true(_pick(BENCH).rests)
	for rule: TalkRule in TEA.rules + BENCH.rules:
		for line in rule.dialogue.lines:
			assert_translated(line.text, "herbaciarnia")


func test_people_and_things_can_be_reached() -> void:
	var map := (load(ROAD) as PackedScene).instantiate()
	var collision := MapCollision.new(map)
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
	for node_name: String in ["RoadTeaWoman", "RoadBench", "RoadBloomless", "RoadNotice", "RoadSignEast"]:
		var cell := Grid.to_cell((map.get_node(node_name) as Node2D).position)
		assert_true(reach.has(cell + Vector2i.DOWN), node_name)
	map.free()


func test_lamplighter_stash_opens_with_four_lamps_in_order() -> void:
	var map := (load(ROAD) as PackedScene).instantiate()
	var roots := map.get_node("RoadRoots") as RootGate
	var collision := MapCollision.new(map)
	for step in 4:
		var post := map.get_node("RoadPost%d" % step) as OrderLamp
		assert_eq(post.step, step)
		assert_eq(post.count, 4)
		assert_eq(roots.calm_flag, LampOrder.new(post.prefix, post.count).solved_flag(), "komplet otwiera schowek")
		var cell := Grid.to_cell(post.position)
		var open := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
		assert_true(MapReach.DIRECTIONS.any(func(d: Vector2i) -> bool: return open.has(cell + d)), "dojście do latarni %d" % step)
	var chest := Grid.to_cell((map.get_node("RoadChest") as Node2D).position)
	assert_false(MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable).has(chest + Vector2i.DOWN),
			"schowek zamknięty korzeniami")
	map.free()


func test_every_fight_is_optional_and_off_the_road() -> void:
	var map := (load(ROAD) as PackedScene).instantiate()
	var all := MapCollision.new(map)
	var open := MapReach.reachable(all.hero_cell, all.bounds, all.is_walkable)
	var near := {}  # kratki, na które potwory mogą wejść albo tuż przy nich
	var xp := 0
	var monsters := 0
	for node in map.get_children():
		if not node is Monster:
			continue
		monsters += 1
		assert_false(node.defeat_flag.is_empty(), "%s wraca po walce" % node.name)
		var home := Grid.to_cell(node.position)
		assert_true(open.has(home), "%s stoi w ścianie albo poza drogą dojścia: %s" % [node.name, home])
		var reach: int = node.wander_radius + 1
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				near[home + Vector2i(x, y)] = true
		xp += node.stats.xp_reward
		for companion: PackedScene in node.companions:
			var other := companion.instantiate() as Monster
			xp += other.stats.xp_reward
			other.free()
	assert_eq(monsters, 3)
	assert_true(xp < 30, "nie zmienia balansu Wakaby: %d PD" % xp)
	var collision := MapCollision.new(map)
	var safe := func(c: Vector2i) -> bool: return collision.is_walkable(c) and not near.has(c)
	var lane := MapReach.reachable(collision.hero_cell, collision.bounds, safe)
	assert_true(lane.has(Grid.to_cell((map.get_node("ExitCapital") as Node2D).position)), "do Wakaby bez walki")
	map.free()


func _pick(talk: Talk) -> TalkRule:
	return talk.pick(TalkContext.new(_has))


func _has(flag: String) -> bool:
	return _flags.has(flag)
