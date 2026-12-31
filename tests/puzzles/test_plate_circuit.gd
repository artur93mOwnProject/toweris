extends TestCase
## Zasady płyt korzeniowych: zwykła zapora i zapora dla dwojga.

const PLATES: Array[Vector2i] = [Vector2i(1, 1), Vector2i(5, 5)]


func test_any_plate_holds_a_plain_gate() -> void:
	assert_true(PlateCircuit.is_open(PLATES, [Vector2i(5, 5), Vector2i(0, 0)] as Array[Vector2i], false))
	assert_false(PlateCircuit.is_open(PLATES, [Vector2i(0, 0)] as Array[Vector2i], false), "nikt nie stoi")


func test_gate_for_two_needs_every_plate() -> void:
	assert_false(PlateCircuit.is_open(PLATES, [Vector2i(5, 5), Vector2i(0, 0)] as Array[Vector2i], true))
	assert_true(PlateCircuit.is_open(PLATES, [Vector2i(5, 5), Vector2i(1, 1)] as Array[Vector2i], true))


func test_gate_without_plates_stays_shut() -> void:
	assert_false(PlateCircuit.is_open([] as Array[Vector2i], PLATES, true))
