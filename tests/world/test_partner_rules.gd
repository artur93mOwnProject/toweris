extends TestCase
## Zasady towarzysza na mapie: ślad, zamiana miejsc, posterunek i zawołanie.

const WALL_X := 5  ## ściana w kolumnie 5 z przejściem w rzędzie 0

var _rules: PartnerRules
var _gate_open := true


func before_each() -> void:
	_rules = PartnerRules.new()
	_rules.join(Vector2i(1, 0))
	_gate_open = true


func _can_walk(c: Vector2i) -> bool:
	if not Rect2i(0, 0, 10, 5).has_point(c):
		return false
	return c.x != WALL_X or (c.y == 0 and _gate_open)


## Bohater idzie, a towarzysz robi po kroku za każdym razem.
func _walk(from: Vector2i, steps: Array[Vector2i]) -> Vector2i:
	var hero := from
	for step in steps:
		_rules.hero_moved(hero, hero + step)
		hero += step
		_follow(hero, 1)
	return hero


func _follow(hero: Vector2i, times: int) -> void:
	for i in times:
		_rules.arrive(_rules.cell + _rules.next_step(hero, _can_walk))


func test_follows_in_the_heros_footsteps() -> void:
	var hero := _walk(Vector2i(2, 0), [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.DOWN, Vector2i.LEFT])
	assert_eq(hero, Vector2i(2, 2))
	assert_eq(_rules.cell, Vector2i(3, 2), "krok za bohaterem")
	assert_eq(_rules.next_step(hero, _can_walk), Vector2i.ZERO, "stoi, gdy bohater stoi")


func test_swaps_places_with_the_hero() -> void:
	_rules.hero_moved(Vector2i(2, 0), Vector2i(1, 0))
	_follow(Vector2i(1, 0), 1)
	assert_eq(_rules.cell, Vector2i(2, 0))


func test_waits_at_the_post_until_called() -> void:
	assert_true(_rules.send_to(Vector2i(4, 3), _can_walk))
	_follow(Vector2i(2, 0), 12)
	assert_true(_rules.is_at_post())
	var hero := _walk(Vector2i(2, 0), [Vector2i.LEFT, Vector2i.LEFT])
	assert_eq(_rules.cell, Vector2i(4, 3), "nie rusza się z płyty")
	assert_false(_rules.is_with(hero))
	assert_true(_rules.recall(hero, _can_walk))
	_follow(hero, 12)
	assert_true(_rules.is_beside(hero) and _rules.is_with(hero))


func test_order_without_a_way_changes_nothing() -> void:
	_gate_open = false
	assert_false(_rules.send_to(Vector2i(8, 0), _can_walk))
	assert_eq(_rules.order, PartnerRules.Order.FOLLOW)
	_rules.wait_at(Vector2i(4, 2))
	assert_false(_rules.recall(Vector2i(8, 0), _can_walk), "bohater za zamkniętą zaporą")
	assert_true(_rules.is_at_post(), "więc zostaje na płycie")


func test_hero_stepping_on_the_post_takes_it_over() -> void:
	_rules.wait_at(Vector2i(4, 2))
	_rules.hero_moved(Vector2i(4, 3), Vector2i(4, 2))
	assert_eq(_rules.order, PartnerRules.Order.FOLLOW)
	_follow(Vector2i(4, 2), 1)
	assert_eq(_rules.cell, Vector2i(4, 3))


func test_cut_off_partner_comes_when_the_way_opens() -> void:
	var hero := Vector2i(6, 0)
	_rules.join(Vector2i(3, 0))
	_rules.recall(hero, _can_walk)
	_rules.hero_moved(hero, hero + Vector2i.RIGHT)
	hero += Vector2i.RIGHT
	_gate_open = false
	_follow(hero, 5)
	assert_true(_rules.cell.x < WALL_X, "czeka przed zaporą")
	_gate_open = true
	_follow(hero, 10)
	assert_true(_rules.is_beside(hero))


func test_catches_up_after_a_scene_but_not_across_the_map() -> void:
	assert_true(_rules.catch_up(Vector2i(4, 0), _can_walk))
	_follow(Vector2i(4, 0), 5)
	assert_eq(_rules.cell, Vector2i(3, 0))
	_gate_open = false
	assert_false(_rules.catch_up(Vector2i(8, 0), _can_walk), "nie ma drogi: ma stanąć przy bohaterze od razu")


func test_hint_before_a_plate_sends_and_then_calls_back() -> void:
	var plates := [Vector2i(3, 0), Vector2i(3, 4)]
	assert_eq(_rules.hint(Vector2i(2, 0), Vector2i(3, 0), plates), PartnerRules.Hint.STAY)
	_rules.send_to(Vector2i(3, 0), _can_walk)
	assert_eq(_rules.hint(Vector2i(2, 0), Vector2i(3, 0), plates), PartnerRules.Hint.CALL)


func test_hint_on_a_plate_only_while_the_partner_waits_elsewhere() -> void:
	var plates := [Vector2i(3, 0), Vector2i(3, 4)]
	var own := Vector2i(3, 4)
	assert_eq(_rules.hint(own, Vector2i(3, 3), plates), PartnerRules.Hint.NONE, "idzie za bohaterem")
	_rules.send_to(Vector2i(3, 0), _can_walk)
	assert_eq(_rules.hint(own, Vector2i(3, 3), plates), PartnerRules.Hint.CALL)
	assert_eq(_rules.hint(Vector2i(2, 2), Vector2i(2, 1), plates), PartnerRules.Hint.NONE, "poza płytami bez napisu")
