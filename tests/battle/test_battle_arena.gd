extends TestCase
## Testy areny walki: postacie po dwóch stronach środka ekranu na wolnych kratkach, kamera nie wychodzi
## poza mapę, arena omija drzewa.

const VIEW := Vector2(480, 270)
const BIG_MAP := Rect2(0, 0, 1600, 1000)
const HERO := Vector2(808, 504)
const MONSTER := Vector2(824, 504)


func test_fighters_stand_near_thirds_of_the_screen() -> void:
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW)
	assert_true(absf(arena.hero_spot.x - (arena.center.x - BattleArena.SPREAD)) <= Grid.TILE_SIZE / 2.0)
	assert_true(absf(arena.monster_spot.x - (arena.center.x + BattleArena.SPREAD)) <= Grid.TILE_SIZE / 2.0)
	assert_eq(arena.hero_spot.y, arena.monster_spot.y, "stoją na jednej linii")
	assert_true(arena.hero_spot.y < arena.center.y + Grid.TILE_SIZE, "nad menu na dole")


func test_feet_are_on_cell_centers() -> void:
	var arena := BattleArena.layout(HERO + Vector2(3, 5), MONSTER, BIG_MAP, VIEW)
	assert_eq(arena.hero_spot, Grid.to_position(Grid.to_cell(arena.hero_spot)))
	assert_eq(arena.monster_spot, Grid.to_position(Grid.to_cell(arena.monster_spot)))


func test_camera_stays_inside_map_near_edge() -> void:
	var arena := BattleArena.layout(Vector2(20, 30), Vector2(36, 30), BIG_MAP, VIEW)
	assert_eq(arena.center, Vector2(240, 135), "róg mapy: ekran przy lewej górnej krawędzi")


func test_map_smaller_than_view_uses_its_middle() -> void:
	var arena := BattleArena.layout(Vector2(10, 10), Vector2(26, 10), Rect2(0, 0, 320, 200), VIEW)
	assert_eq(arena.center, Vector2(160, 100))


func test_arena_moves_off_a_tree() -> void:
	var plain := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW)
	var tree := Grid.to_cell(plain.hero_spot)
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, func(c: Vector2i) -> bool: return c != tree)
	assert_ne(Grid.to_cell(arena.hero_spot), tree, "bohater nie stoi na drzewie")
	assert_true(arena.center.distance_to(plain.center) <= 2 * Grid.TILE_SIZE, "przesunięcie o kratkę, dwie")


func test_prefers_a_clear_path_between_fighters() -> void:
	var plain := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW)
	var row := Grid.to_cell(plain.hero_spot).y
	var middle := Grid.to_cell((plain.hero_spot + plain.monster_spot) / 2.0)
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, func(c: Vector2i) -> bool: return c != middle)
	assert_true(arena.path_cells().all(func(c: Vector2i) -> bool: return c != middle), "doskok nie przez drzewo")
	assert_ne(Grid.to_cell(arena.hero_spot).y, row, "arena zeszła o rząd niżej albo wyżej")


func test_feet_only_when_no_clear_path_nearby() -> void:
	var wall_x := Grid.to_cell(HERO).x
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, func(c: Vector2i) -> bool: return c.x != wall_x)
	assert_ne(Grid.to_cell(arena.hero_spot).x, wall_x)
	assert_ne(Grid.to_cell(arena.monster_spot).x, wall_x)


func test_nowhere_free_falls_back_to_the_encounter() -> void:
	var plain := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW)
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, func(_c: Vector2i) -> bool: return false)
	assert_eq(arena.center, plain.center)


func test_prefers_no_tree_crowns_over_the_arena() -> void:
	var plain := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW)
	var trunk := Grid.to_cell((plain.hero_spot + plain.monster_spot) / 2.0) + Vector2i(0, 2)
	var arena := BattleArena.layout(HERO, MONSTER, BIG_MAP, VIEW, func(c: Vector2i) -> bool: return c != trunk)
	var row := Grid.to_cell(arena.hero_spot).y
	assert_true(trunk.y < row or trunk.y > row + BattleArena.CLEAR_ROWS_BELOW or not arena.path_cells().any(
		func(c: Vector2i) -> bool: return c.x == trunk.x), "pień drzewa tuż pod areną: korona by ją zasłoniła")
