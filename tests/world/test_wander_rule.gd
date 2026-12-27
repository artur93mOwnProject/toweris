extends TestCase
## Testy krążenia potworów: środek pomieszczenia zamiast ścian, wyjście z kąta i ruch w wąskim przejściu.

const ROOM := Rect2i(0, 0, 9, 9)
const TUNNEL := Rect2i(0, 0, 9, 1)


func _in_room(c: Vector2i) -> bool:
	return ROOM.has_point(c)


func _in_tunnel(c: Vector2i) -> bool:
	return TUNNEL.has_point(c)


func test_monster_in_the_middle_never_goes_to_the_wall() -> void:
	assert_true(WanderRule.may_step(Vector2i(4, 4), Vector2i(4, 5), _in_room))
	assert_false(WanderRule.may_step(Vector2i(7, 4), Vector2i(8, 4), _in_room), "kratka przy ścianie")
	assert_false(WanderRule.may_step(Vector2i(4, 2), Vector2i(4, 1), _in_room), "głowa zasłoniłaby ścianę")


func test_monster_in_a_corner_walks_out() -> void:
	assert_true(WanderRule.may_step(Vector2i(0, 0), Vector2i(1, 0), _in_room))
	assert_false(WanderRule.may_step(Vector2i(1, 0), Vector2i(0, 0), _in_room))


func test_monster_in_a_tunnel_still_moves() -> void:
	assert_true(WanderRule.may_step(Vector2i(4, 0), Vector2i(5, 0), _in_tunnel))
	assert_false(WanderRule.may_step(Vector2i(4, 0), Vector2i(4, 1), _in_tunnel), "ściana")
