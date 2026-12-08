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
	_flags.append_array(["firewood_collected", "king_slime_defeated"])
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


func test_every_marker_hangs_above_the_character() -> void:
	for marker: TalkRule.Marker in [TalkRule.Marker.QUEST, TalkRule.Marker.TURN_IN]:
		var shape := QuestMarkerArt.pixels(marker)
		assert_false(shape.is_empty())
		var origin := QuestMarkerArt.origin(marker, -30.0)
		for pixel in QuestMarkerArt.outline(shape):
			assert_true(origin.y + pixel.y < -30.0, "znacznik nachodzi na postać")


func test_top_of_sprite_skips_transparent_margin() -> void:
	var image := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	image.set_pixel(8, 4, Color.WHITE)
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.offset = Vector2(0, -12)
	assert_eq(QuestMarkerArt.top_of(sprite), -16.0)  # -12 - 16/2 + 4
	assert_eq(QuestMarkerArt.top_of(null), QuestMarkerArt.DEFAULT_TOP)
	sprite.free()
