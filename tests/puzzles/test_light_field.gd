extends TestCase
## Promień latarni sygnałowej: leci prosto, odbija się w lustrach, gaśnie na ścianie i otwiera korzenie na swojej drodze.

const ROOM := Rect2i(0, 0, 10, 10)
const SOURCE := Vector2i(0, 5)


func _field(mirrors := {}, sources := {SOURCE: Vector2i.RIGHT}, lamps: Array[Vector2i] = []) -> LightField:
	return LightField.new(lamps, sources, mirrors, func(c: Vector2i) -> bool: return not ROOM.has_point(c))


func test_beam_goes_straight_to_the_wall() -> void:
	var beam: Array = _field().beams[0]
	assert_eq(beam[0], SOURCE)
	assert_eq(beam[-1], Vector2i(9, 5))


func test_mirrors_turn_the_beam_both_ways() -> void:
	var mirror := Vector2i(4, 5)
	assert_eq(_field({mirror: true}).beams[0][-1], Vector2i(4, 0), "„/” w górę")
	assert_eq(_field({mirror: false}).beams[0][-1], Vector2i(4, 9), "„\\” w dół")


func test_reflection_can_be_reversed() -> void:
	for slash: bool in [true, false]:
		for step in CavePuzzle.STEPS:
			var out := LightField.reflect(step, slash)
			assert_eq(LightField.reflect(-out, slash), -step)


func test_roots_open_only_on_the_way_of_the_beam() -> void:
	assert_true(_field().opens(Rect2i(6, 3, 1, 4)))
	assert_false(_field().opens(Rect2i(6, 0, 1, 4)))
	assert_false(_field({}, {}).opens(Rect2i(6, 3, 1, 4)), "bez światła")


func test_plain_lamp_still_shines_around() -> void:
	var lamps: Array[Vector2i] = [Vector2i(5, 1)]
	assert_true(_field({}, {}, lamps).opens(Rect2i(6, 3, 1, 4)))


func test_mirrors_in_a_loop_end() -> void:
	var loop := {Vector2i(4, 5): true, Vector2i(4, 2): true, Vector2i(8, 2): false, Vector2i(8, 5): true}
	assert_true(_field(loop).beams[0].size() <= LightField.MAX_LENGTH + 1)
