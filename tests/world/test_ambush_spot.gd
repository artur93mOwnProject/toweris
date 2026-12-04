extends TestCase
## Testy AmbushSpot: gdzie wyskoczy potwór z zasadzki względem bohatera.

const HERO := Vector2i(10, 10)
const SINGLE := Rect2i(0, 0, 1, 1)
const WIDE := Rect2i(-1, 0, 3, 1)  # King Slime: 3 kratki w poziomie

var _blocked: Array[Vector2i] = []


func _free(c: Vector2i) -> bool:
	return c != HERO and not _blocked.has(c)


func test_prefers_cell_in_front_of_hero() -> void:
	assert_eq(AmbushSpot.find(HERO, Vector2i.UP, SINGLE, _free), Vector2i(10, 9))


func test_tries_other_directions_when_front_is_blocked() -> void:
	_blocked.append(Vector2i(10, 9))
	assert_eq(AmbushSpot.find(HERO, Vector2i.UP, SINGLE, _free), Vector2i(10, 11), "najpierw dół")


func test_wide_monster_does_not_overlap_hero() -> void:
	assert_eq(AmbushSpot.find(HERO, Vector2i.LEFT, WIDE, _free), Vector2i(10, 11), "obok w poziomie się nie mieści, dół tak")
	_blocked.append_array([Vector2i(9, 11), Vector2i(9, 9)])
	assert_eq(AmbushSpot.find(HERO, Vector2i.LEFT, WIDE, _free), Vector2i(8, 10), "w lewo dwie kratki dalej")


func test_none_when_everything_is_blocked() -> void:
	assert_eq(AmbushSpot.find(HERO, Vector2i.UP, SINGLE, func(_c: Vector2i) -> bool: return false), AmbushSpot.NONE)


func test_direction_to_monster() -> void:
	assert_eq(AmbushSpot.direction(HERO, Vector2i(10, 9)), Vector2i.UP)
	assert_eq(AmbushSpot.direction(HERO, Vector2i(8, 10)), Vector2i.LEFT)
	assert_eq(AmbushSpot.direction(HERO, Vector2i(11, 12)), Vector2i.DOWN, "bardziej w pionie")
