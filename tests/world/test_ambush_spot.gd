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


func test_hero_retreats_three_cells_backwards() -> void:
	assert_eq(AmbushSpot.retreat(HERO, Vector2i.DOWN, _free), Vector2i(10, 7))


func test_retreat_stops_before_an_obstacle() -> void:
	_blocked.append(Vector2i(10, 8))
	assert_eq(AmbushSpot.retreat(HERO, Vector2i.DOWN, _free), Vector2i(10, 9))
	_blocked.append(Vector2i(10, 9))
	assert_eq(AmbushSpot.retreat(HERO, Vector2i.DOWN, _free), HERO, "za plecami ściana: zostaje")


func test_monster_lands_one_cell_before_the_old_spot() -> void:
	var back := Vector2i(10, 7)
	var free := func(c: Vector2i) -> bool: return c != back and not _blocked.has(c)
	assert_eq(AmbushSpot.landing(HERO, back, Vector2i.DOWN, WIDE, free), Vector2i(10, 9))
	_blocked.append(Vector2i(9, 9))
	assert_eq(AmbushSpot.landing(HERO, back, Vector2i.DOWN, WIDE, free), Vector2i(10, 8), "nie mieści się: tuż przed bohaterem")
