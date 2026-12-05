extends TestCase
## Testy reguł walki bez sceny: koniec walki, wybór celów, PD za zwycięstwo i kto je dostaje.


func _battler(hp: int, xp_reward := 0) -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = hp
	stats.xp_reward = xp_reward
	return Battler.new(stats)


func _down(hp := 5) -> Battler:
	var b := _battler(hp)
	b.take_damage(99)
	return b


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_battle_goes_on_while_both_sides_stand() -> void:
	var party: Array[Battler] = [_battler(10)]
	var enemies: Array[Battler] = [_down(), _battler(5)]
	assert_eq(BattleRules.outcome(party, enemies), BattleRules.Outcome.ONGOING)


func test_won_when_every_enemy_is_down() -> void:
	var party: Array[Battler] = [_down(), _battler(10)]
	var enemies: Array[Battler] = [_down(), _down()]
	assert_eq(BattleRules.outcome(party, enemies), BattleRules.Outcome.WON)


func test_lost_when_whole_party_is_down() -> void:
	var party: Array[Battler] = [_down(), _down()]
	var enemies: Array[Battler] = [_battler(5)]
	assert_eq(BattleRules.outcome(party, enemies), BattleRules.Outcome.LOST)


func test_hero_strikes_first_standing_enemy() -> void:
	var slime := _battler(5)
	var enemies: Array[Battler] = [_down(), slime, _battler(5)]
	assert_eq(BattleRules.hero_target(enemies), slime)


func test_no_target_when_everyone_is_down() -> void:
	var enemies: Array[Battler] = [_down()]
	assert_eq(BattleRules.hero_target(enemies), null)
	assert_eq(BattleRules.enemy_target(enemies, _rng(1)), null)


func test_enemy_never_targets_fallen_hero() -> void:
	var standing := _battler(10)
	var party: Array[Battler] = [_down(), standing, _down()]
	for i in 20:
		assert_eq(BattleRules.enemy_target(party, _rng(i)), standing, "ziarno %d" % i)


func test_enemy_target_spreads_over_standing_heroes() -> void:
	var a := _battler(10)
	var b := _battler(10)
	var party: Array[Battler] = [a, b]
	var rng := _rng(7)
	var hit := {}
	for i in 40:
		hit[BattleRules.enemy_target(party, rng)] = true
	assert_eq(hit.size(), 2, "losowo trafia obu bohaterów")


func test_xp_is_sum_of_all_enemies() -> void:
	var enemies: Array[Battler] = [_battler(5, 4), _battler(5, 6)]
	assert_eq(BattleRules.xp_reward(enemies), 10)


func test_only_standing_heroes_get_xp() -> void:
	var standing := _battler(10)
	var party: Array[Battler] = [_down(), standing]
	assert_eq(BattleRules.rewarded(party), [standing] as Array[Battler])
