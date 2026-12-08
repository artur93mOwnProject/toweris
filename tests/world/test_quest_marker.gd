extends TestCase
## Testy znacznika zadania: który znak wynika z flag (Talk.marker) i jak jest ułożony (QuestMarkerArt).

const MOM := preload("res://data/talks/mom.tres")

var _flags: Array[String] = []


func _mom_marker() -> TalkRule.Marker:
	var has := func(flag: String) -> bool: return _flags.has(flag)
	return MOM.marker(TalkContext.new(has))


func test_mom_marker_follows_the_firewood_quest() -> void:
	assert_eq(_mom_marker(), TalkRule.Marker.QUEST, "przed zleceniem")
	_flags.append("quest_firewood")
	assert_eq(_mom_marker(), TalkRule.Marker.NONE, "w trakcie zbierania")
	_flags.append("firewood_collected")
	assert_eq(_mom_marker(), TalkRule.Marker.TURN_IN, "drewno zebrane: mapa prowadzi do domu")
	_flags.append("king_slime_defeated")
	assert_eq(_mom_marker(), TalkRule.Marker.TURN_IN, "powrót z drewnem")
	_flags.append("prologue_done")
	assert_eq(_mom_marker(), TalkRule.Marker.NONE, "po oddaniu")


func test_talk_without_matching_rule_has_no_marker() -> void:
	assert_eq(Talk.new().marker(TalkContext.new(func(_flag: String) -> bool: return false)), TalkRule.Marker.NONE)
	assert_false(Talk.new().has_markers())
	assert_true(MOM.has_markers())


func test_outline_surrounds_shape_without_overlap() -> void:
	var shape: Array[Vector2i] = [Vector2i.ZERO]
	var outline := QuestMarkerArt.outline(shape)
	assert_eq(outline.size(), 8)
	assert_false(outline.has(Vector2i.ZERO))


func test_every_marker_hangs_above_the_object() -> void:
	var bounds := Rect2(-10, -30, 20, 36)
	for marker: TalkRule.Marker in QuestMarkerArt.SHAPES:
		var origin := QuestMarkerArt.origin(marker, bounds)
		for frame in QuestMarkerArt.SHAPES[marker].size():
			var shape := QuestMarkerArt.pixels(marker, frame)
			assert_false(shape.is_empty())
			for pixel in QuestMarkerArt.outline(shape):
				assert_true(origin.y + pixel.y < bounds.position.y, "znacznik nachodzi na obiekt")


func test_pickup_sparkle_blinks() -> void:
	assert_eq(QuestMarkerArt.frame_at(TalkRule.Marker.PICKUP, 0.0), 0)
	assert_eq(QuestMarkerArt.frame_at(TalkRule.Marker.PICKUP, QuestMarkerArt.FRAME_TIME * 1.5), 1)
	assert_eq(QuestMarkerArt.frame_at(TalkRule.Marker.PICKUP, QuestMarkerArt.FRAME_TIME * 2.5), 0)
	assert_eq(QuestMarkerArt.frame_at(TalkRule.Marker.QUEST, 5.0), 0)


func test_axe_stump_sparkles_until_the_axe_is_taken() -> void:
	var stump: Talk = load("res://data/talks/chopping_log.tres")
	var has := func(flag: String) -> bool: return _flags.has(flag)
	assert_eq(stump.marker(TalkContext.new(has)), TalkRule.Marker.PICKUP)
	_flags.append("axe_taken")
	assert_eq(stump.marker(TalkContext.new(has)), TalkRule.Marker.NONE)


func test_fallen_log_sparkles_only_with_axe_equipped() -> void:
	var log_talk: Talk = load("res://data/talks/fallen_log.tres")
	var has := func(_flag: String) -> bool: return false
	assert_eq(log_talk.marker(TalkContext.new(has)), TalkRule.Marker.NONE)
	var equipped := func(_item: Item) -> bool: return true
	assert_eq(log_talk.marker(TalkContext.new(has, equipped)), TalkRule.Marker.PICKUP)
