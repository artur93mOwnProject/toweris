extends TestCase
## Testy areny walki: postacie po dwóch stronach środka ekranu, kamera nie wychodzi poza mapę.

const VIEW := Vector2(480, 270)
const BIG_MAP := Rect2(0, 0, 1600, 1000)


func test_fighters_stand_at_thirds_of_the_screen() -> void:
	var arena := BattleArena.layout(Vector2(800, 500), Vector2(816, 500), BIG_MAP, VIEW)
	assert_eq(arena.center, Vector2(808, 500))
	assert_eq(arena.hero_spot.x, arena.center.x - 80)
	assert_eq(arena.monster_spot.x, arena.center.x + 80)
	assert_eq(arena.hero_spot.y, arena.monster_spot.y, "stoją na jednej linii")
	assert_true(arena.hero_spot.y < arena.center.y, "trochę nad środkiem, nad menu")


func test_camera_stays_inside_map_near_edge() -> void:
	var arena := BattleArena.layout(Vector2(20, 30), Vector2(36, 30), BIG_MAP, VIEW)
	assert_eq(arena.center, Vector2(240, 135), "róg mapy: ekran przy lewej górnej krawędzi")
	assert_true(arena.hero_spot.x > 0)


func test_map_smaller_than_view_uses_its_middle() -> void:
	var arena := BattleArena.layout(Vector2(10, 10), Vector2(26, 10), Rect2(0, 0, 320, 200), VIEW)
	assert_eq(arena.center, Vector2(160, 100))


func test_spots_are_whole_pixels() -> void:
	var arena := BattleArena.layout(Vector2(800.4, 500.6), Vector2(817, 500), BIG_MAP, VIEW)
	assert_eq(arena.hero_spot, arena.hero_spot.round())
	assert_eq(arena.monster_spot, arena.monster_spot.round())
