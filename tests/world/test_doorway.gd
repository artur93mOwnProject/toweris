extends TestCase
## Przy podwójnych drzwiach postać staje na ich środku.

const DOOR := Rect2i(17, 2, 2, 1)


func test_both_cells_lean_to_the_middle() -> void:
	assert_eq(Doorway.shift(DOOR, Vector2i(17, 2)), 8)
	assert_eq(Doorway.shift(DOOR, Vector2i(18, 2)), -8)
	assert_eq(Doorway.shift(DOOR, Vector2i(17, 3)), 8, "próg przed drzwiami")


func test_walking_sideways_past_the_door_does_not_jump() -> void:
	for x: int in [17, 18]:
		assert_eq(Doorway.shift(DOOR, Vector2i(x, 3), false), 0)
	assert_eq(Doorway.shift(DOOR, Vector2i(17, 2), false), 8, "w samych drzwiach zawsze na środku")


func test_away_from_the_door_and_other_exits_stay_put() -> void:
	assert_eq(Doorway.shift(DOOR, Vector2i(17, 4)), 0)
	assert_eq(Doorway.shift(DOOR, Vector2i(19, 2)), 0)
	assert_eq(Doorway.shift(Rect2i(0, 0, 4, 1), Vector2i(1, 0)), 0, "droga przez brzeg mapy")
	assert_eq(Doorway.shift(Rect2i(5, 5, 1, 1), Vector2i(5, 5)), 0)


func test_front_only_thing_is_reached_from_below() -> void:
	var bell := (load("res://scenes/world/objects/wakaba/hanataka_bell.tscn") as PackedScene).instantiate() as Interactable
	assert_true(bell.accepts(Vector2i.UP))
	for side: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		assert_false(bell.accepts(side), "od tyłu i z boku")
	bell.free()
