extends TestCase
## Testy areny walki: strony po dwóch stronach środka ekranu na kratkach, po których da się chodzić,
## szyk dla większej drużyny, pole walki obejmuje wszystkich, kamera nie wychodzi poza mapę.

const VIEW := Vector2(480, 270)
const BIG_MAP := Rect2(0, 0, 1600, 1000)
const SPREAD := 80.0  ## 1/3 ekranu na stronę
const HERO := Vector2(808, 504)
const MONSTER := Vector2(824, 504)


func test_first_fighters_stand_near_thirds_of_the_screen() -> void:
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW)
	assert_true(absf(arena.hero_spots[0].x - (arena.center.x - SPREAD)) <= Grid.TILE_SIZE / 2.0)
	assert_true(absf(arena.monster_spots[0].x - (arena.center.x + SPREAD)) <= Grid.TILE_SIZE / 2.0)
	assert_eq(arena.hero_spots[0].y, arena.monster_spots[0].y, "stoją na jednej linii")


func test_feet_are_on_cell_centers() -> void:
	var arena := BattleArena.layout(HERO + Vector2(3, 5), MONSTER, BIG_MAP, VIEW, Callable(), 4, 4)
	for spot in arena.hero_spots + arena.monster_spots:
		assert_eq(spot, Grid.to_position(Grid.to_cell(spot)))


func test_bigger_party_lines_up_on_its_own_side() -> void:
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, Callable(), 4, 3)
	assert_eq(arena.hero_spots.size(), 4)
	assert_eq(arena.monster_spots.size(), 3)
	for spot in arena.hero_spots:
		assert_true(spot.x < arena.center.x, "bohaterowie po lewej")
	for spot in arena.monster_spots:
		assert_true(spot.x > arena.center.x, "potwory po prawej")
	var cells := {}
	for spot in arena.hero_spots + arena.monster_spots:
		cells[Grid.to_cell(spot)] = true
	assert_eq(cells.size(), 7, "każdy na własnej kratce")


func test_field_covers_everyone_with_their_bodies() -> void:
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, Callable(), 4, 4)
	var field := arena.field()
	for spot in arena.hero_spots + arena.monster_spots:
		assert_true(field.has_point(spot), "stopy w polu")
		assert_true(field.has_point(spot + Vector2.UP * (BattleArena.BODY_HEIGHT - 1)), "głowa w polu")
	assert_true(BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW).field().size.y < field.size.y, "pole rośnie z drużyną")


func test_camera_stays_inside_map_near_edge() -> void:
	var arena := BattleArena.layout(Vector2(20, 30), Vector2(36, 30), BIG_MAP, VIEW)
	assert_eq(arena.center, Vector2(240, 135), "róg mapy: ekran przy lewej górnej krawędzi")


func test_map_smaller_than_view_uses_its_middle() -> void:
	var arena := BattleArena.layout(Vector2(10, 10), Vector2(26, 10), Rect2(0, 0, 320, 200), VIEW)
	assert_eq(arena.center, Vector2(160, 100))


func test_arena_moves_off_unwalkable_cells() -> void:
	var plain := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW)
	var water := Grid.to_cell(plain.hero_spots[0])
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, func(c: Vector2i) -> bool: return c != water)
	assert_ne(Grid.to_cell(arena.hero_spots[0]), water, "nikt nie stoi w wodzie ani w ścianie")
	assert_true(arena.center.distance_to(plain.center) <= Grid.TILE_SIZE, "przesunięcie o kratkę")


func test_nowhere_to_stand_falls_back_to_the_encounter() -> void:
	var plain := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW)
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, func(_c: Vector2i) -> bool: return false)
	assert_eq(arena.center, plain.center)


## Pionowy korytarz szeroki na 4 kratki: poziomo nie ma jak stanąć, więc walka idzie w pionie.
func test_narrow_vertical_tunnel_gives_a_vertical_fight() -> void:
	var tunnel := func(c: Vector2i) -> bool: return c.x >= 49 and c.x <= 52
	for monsters in [1, 2, 3]:
		var arena := BattleArena.layout(HERO, HERO + Vector2(0, -16), BIG_MAP, VIEW, tunnel, 1, monsters)
		assert_true(arena.vertical)
		assert_eq(arena.hero_facing(), Vector2i.UP)
		_assert_legal(arena, tunnel)


func test_nobody_fights_through_a_wall() -> void:
	var wall := func(c: Vector2i) -> bool: return c.x != 53  # za ścianą też jest podłoga
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, wall, 1, 2)
	_assert_legal(arena, wall)
	for spot in arena.hero_spots + arena.monster_spots:
		assert_true(Grid.to_cell(spot).x < 53, "wszyscy po stronie bohatera")


func test_tight_corner_still_uses_only_free_cells() -> void:
	var nook := func(c: Vector2i) -> bool: return Rect2i(50, 31, 3, 2).has_point(c)
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, nook, 1, 3)
	_assert_legal(arena, nook)
	var cells := {}
	for spot in arena.hero_spots + arena.monster_spots:
		cells[spot] = true
	assert_eq(cells.size(), 4, "każdy na własnej kratce")


func test_formations_never_share_a_cell() -> void:
	for formation in BattleFormation.all():
		var cells := {}
		for i in 4:
			cells[formation.hero_cell(Vector2i.ZERO, i)] = true
			cells[formation.monster_cell(Vector2i.ZERO, i)] = true
		assert_eq(cells.size(), 8)


func _assert_legal(arena: BattleArena, can_stand: Callable) -> void:
	for spot in arena.hero_spots + arena.monster_spots:
		assert_true(can_stand.call(Grid.to_cell(spot)), "ktoś stoi w ścianie: %s" % Grid.to_cell(spot))
