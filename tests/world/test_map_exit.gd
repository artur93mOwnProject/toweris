extends TestCase
## Testy przejść między mapami i otworów w obiektach.

var exit: MapExit


func before_each() -> void:
	exit = MapExit.new()
	exit.cell = Vector2i(20, 23)
	exit.area = Rect2i(0, 0, 3, 1)


func after_each() -> void:
	exit.free()


func test_exit_with_target_is_open_and_walkable() -> void:
	exit.target_map = "res://scenes/world/home.tscn"
	assert_false(exit.is_locked())
	assert_true(exit.contains(Vector2i(22, 23)))
	assert_false(exit.blocks(Vector2i(22, 23)), "otwarte przejście nie blokuje")


func test_exit_without_target_is_locked() -> void:
	assert_true(exit.is_locked())
	assert_true(exit.blocks(Vector2i(20, 23)))


func test_exit_with_locked_dialogue_is_locked_even_with_target() -> void:
	exit.target_map = "res://scenes/world/home.tscn"
	exit.locked_dialogue = Dialogue.new()
	assert_true(exit.is_locked())
	assert_true(exit.blocks(Vector2i(21, 23)))


func test_exit_with_open_flag_is_locked_until_flag_is_set() -> void:
	var flags := {}
	exit.has_flag = func(flag: String) -> bool: return flags.has(flag)
	exit.target_map = "res://scenes/world/forest_1.tscn"
	exit.locked_dialogue = Dialogue.new()
	exit.open_flag = "quest"
	assert_true(exit.is_locked())
	flags["quest"] = true
	assert_false(exit.is_locked(), "po ustawieniu flagi przejście się otwiera")


func test_exit_does_not_block_outside_area() -> void:
	assert_false(exit.blocks(Vector2i(23, 23)))
	assert_false(exit.contains(Vector2i(21, 22)))


func test_map_object_opening_does_not_block() -> void:
	var house := MapObject.new()
	house.footprint = Rect2i(-1, -4, 4, 5)
	house.openings = [Vector2i.ZERO] as Array[Vector2i]
	house.cell = Vector2i(17, 12)
	assert_false(house.blocks(Vector2i(17, 12)), "drzwi")
	assert_true(house.blocks(Vector2i(18, 12)), "ściana obok drzwi")
	house.free()
