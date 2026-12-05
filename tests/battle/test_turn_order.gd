extends TestCase
## Testy kolejki tur i zamiarów potworów.


func _battler(hp: int, guard_turns := 0) -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = hp
	stats.guard_regrow_turns = guard_turns
	return Battler.new(stats)


func test_party_moves_first_and_fallen_are_skipped() -> void:
	var hero := _battler(10)
	var slime := _battler(5)
	var fallen := _battler(5)
	fallen.take_damage(99)
	var party: Array[Battler] = [hero]
	var enemies: Array[Battler] = [fallen, slime]
	assert_eq(TurnOrder.round(party, enemies), [hero, slime] as Array[Battler])


func test_intent_shows_when_armour_returns() -> void:
	var king := _battler(30, 3)
	assert_eq(EnemyIntent.guard_returns_in(king), 0, "pancerz cały")
	king.guard.shatter()
	assert_eq(EnemyIntent.guard_returns_in(king), 3)
	king.guard.tick()
	assert_eq(EnemyIntent.guard_returns_in(king), 2)
	assert_eq(EnemyIntent.guard_returns_in(_battler(5)), 0, "bez pancerza")
	assert_eq(EnemyIntent.kind(king), EnemyIntent.Kind.ATTACK)
