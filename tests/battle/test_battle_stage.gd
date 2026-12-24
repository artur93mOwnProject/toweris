extends TestCase
## Testy obliczeń sceny walki: kto wraca na kratkę, gdzie patrzy bohater po walce, podskoki i najdłuższy bieg.


func _battler(hp: int) -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = hp
	return Battler.new(stats)


func test_heroes_always_return_home_and_defeated_monsters_do_not() -> void:
	var hero := _battler(10)
	var slime := _battler(5)
	var party: Array[Battler] = [hero]
	assert_true(BattleStage.returns_home(hero, party))
	assert_true(BattleStage.returns_home(slime, party), "żywy potwór (ucieczka, przegrana) wraca na kratkę")
	hero.take_damage(99)
	slime.take_damage(99)
	assert_true(BattleStage.returns_home(hero, party), "nieprzytomny bohater też wraca")
	assert_false(BattleStage.returns_home(slime, party), "pokonany potwór znika")


func test_hero_faces_where_the_monster_stood() -> void:
	assert_eq(BattleStage.facing_after(Vector2(100, 50), Vector2(140, 50)), Vector2i.RIGHT)
	assert_eq(BattleStage.facing_after(Vector2(100, 50), Vector2(60, 90)), Vector2i.LEFT)
	assert_eq(BattleStage.facing_after(Vector2(100, 50), Vector2(100, 10)), Vector2i.RIGHT, "nad bohaterem: w prawo")


func test_monster_hops_at_least_once() -> void:
	assert_eq(BattleStage.hops_for(0.05), 1, "krótki bieg: jeden podskok")
	assert_eq(BattleStage.hops_for(BattleStage.HOP_TIME * 3), 3)


func test_waits_for_longest_run() -> void:
	var distances: Array[float] = [40.0, 120.0, 80.0]
	assert_eq(BattleStage.longest(distances), 1)
	var same: Array[float] = [50.0, 50.0]
	assert_eq(BattleStage.longest(same), 0, "przy remisie pierwszy")


func test_monster_with_full_guard_looks_cooler() -> void:
	var king := _battler(20)
	assert_eq(BattleStage.guard_tint(king), Color.WHITE, "bez pancerza zwykły kolor")
	king.guard = Guard.new(2)
	assert_eq(BattleStage.guard_tint(king), BattleStage.GUARD_TINT, "cały pancerz: chłodny odcień")
	king.guard.shatter()
	assert_eq(BattleStage.guard_tint(king), Color.WHITE, "rozbity pancerz: zwykły kolor")


func test_big_monster_stops_further_from_its_target() -> void:
	var side := Battle.dash_gap(Vector2.RIGHT, 1)
	assert_eq(side, Battle.DASH_GAP)
	assert_eq(Battle.dash_gap(Vector2.LEFT, 3), side + Grid.TILE_SIZE, "szeroki na 3 kratki: kratka dalej")
	assert_eq(Battle.dash_gap(Vector2.UP, 3), Battle.DASH_GAP_VERTICAL, "w pionie szerokość nie zasłania")
