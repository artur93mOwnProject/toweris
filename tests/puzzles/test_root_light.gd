extends TestCase
## Zasady iskier i światła w zagadce z korzeniami.


func test_lamps_hold_sparks() -> void:
	assert_eq(RootLight.sparks_left(0), 2)
	assert_eq(RootLight.sparks_left(1), 1)
	assert_eq(RootLight.sparks_left(2), 0)
	assert_true(RootLight.can_toggle(false, 1))
	assert_false(RootLight.can_toggle(false, 2), "brak iskier")
	assert_true(RootLight.can_toggle(true, 2), "zapaloną zawsze można zgasić")


func test_roots_open_only_in_the_light() -> void:
	var roots := Rect2i(10, 0, 1, 5)
	assert_eq(RootLight.center_of(roots), Vector2(10, 2))
	var near: Array[Vector2i] = [Vector2i(1, 2)]
	var far: Array[Vector2i] = [Vector2i(0, 2)]
	var none: Array[Vector2i] = []
	assert_true(RootLight.is_open(roots, near))
	assert_false(RootLight.is_open(roots, far))
	assert_false(RootLight.is_open(roots, none))
	assert_true(RootLight.is_open(roots, far + near), "wystarczy jedna")
