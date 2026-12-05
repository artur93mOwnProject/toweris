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


func _armored(hp: int, regrow := 2) -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = hp
	stats.guard_regrow_turns = regrow
	return Battler.new(stats)


func _skill(breaks_guard: bool, power := 2.0) -> Skill:
	var skill := Skill.new()
	skill.breaks_guard = breaks_guard
	skill.power = power
	return skill


func test_plain_strike_deals_damage() -> void:
	var slime := _battler(20)
	var hit := BattleRules.strike(_battler(10), slime, null, _rng(1))
	assert_false(hit.blocked)
	assert_false(hit.broke_guard)
	assert_true(hit.damage >= 1, "atak 1–2 zadaje obrażenia")
	assert_eq(slime.hp, 20 - hit.damage, "cel traci tyle HP, ile pokazuje liczba")


func test_full_guard_bounces_plain_strike_and_ordinary_skill() -> void:
	var king := _armored(20)
	for skill: Skill in [null, _skill(false)]:
		var hit := BattleRules.strike(_battler(10), king, skill, _rng(1))
		assert_true(hit.blocked)
		assert_eq(hit.damage, 0)
	assert_eq(king.hp, 20, "pancerz nie przepuścił obrażeń")
	assert_true(king.has_guard_up(), "pancerz cały")


func test_guard_breaker_shatters_guard_and_hits() -> void:
	var king := _armored(20)
	var hit := BattleRules.strike(_battler(10), king, _skill(true), _rng(1))
	assert_false(hit.blocked)
	assert_true(hit.broke_guard)
	assert_false(king.has_guard_up(), "pancerz rozbity")
	assert_true(hit.damage >= 2, "umiejętność z mocą 2 zadaje podwójne obrażenia")
	var next := BattleRules.strike(_battler(10), king, null, _rng(2))
	assert_false(next.blocked, "rozbity pancerz przepuszcza zwykłe ciosy")
	assert_false(next.broke_guard)


func test_defending_target_takes_half() -> void:
	var hero := _battler(20)
	hero.defend()
	var attacker := _battler(10)
	attacker.stats.attack_min = 4
	attacker.stats.attack_max = 4
	assert_eq(BattleRules.strike(attacker, hero, null, _rng(1)).damage, 2)


func test_hero_learns_guard_breaker_from_first_bounce_only() -> void:
	var cleave := _skill(true)
	var king := _armored(20)
	king.stats.guard_lesson = cleave
	var hero := _battler(10)
	var party: Array[Battler] = [hero]
	assert_eq(BattleRules.guard_lesson(hero, king, party), cleave)
	hero.learn(cleave)
	assert_eq(BattleRules.guard_lesson(hero, king, party), null, "zna już taki cios")


func test_monsters_and_lessonless_guards_teach_nothing() -> void:
	var king := _armored(20)
	var hero := _battler(10)
	var party: Array[Battler] = [hero]
	assert_eq(BattleRules.guard_lesson(hero, king, party), null, "potwór bez lekcji")
	king.stats.guard_lesson = _skill(true)
	assert_eq(BattleRules.guard_lesson(_battler(10), king, party), null, "potwór spoza drużyny się nie uczy")
