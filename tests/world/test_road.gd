extends TestCase
## Trakt do Wakaby: droga przez mapę, spotkanie z Higanem i cel na mapie.

const ROAD := "res://scenes/world/road.tscn"
const CAMP := "res://scenes/world/camp.tscn"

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


func _has(flag: String) -> bool:
	return _flags.has(flag)
