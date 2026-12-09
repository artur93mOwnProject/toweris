extends TestCase
## Testy statystyk w walce: Obrona, Obrona magiczna, Moc, Szybkość, Szczęście i przyrosty na poziom.


func _battler(attack := 4) -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = 100
	stats.damage_min = attack
	stats.damage_max = attack
	return Battler.new(stats)


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _skill(element := Element.Kind.NONE, power := 2.0) -> Skill:
	var skill := Skill.new()
	skill.power = power
	skill.element = element
	return skill


func test_defense_scales_damage_but_hit_stays_at_least_one() -> void:
	assert_eq(DamageRules.mitigate(10, 0), 10)
	assert_eq(DamageRules.mitigate(10, 10), 5, "Obrona 10 to połowa")
	assert_eq(DamageRules.mitigate(5, 2), 4, "5 × 10/12 = 4.17")
	assert_eq(DamageRules.mitigate(1, 50), 1, "trafienie zawsze za co najmniej 1")
	assert_eq(DamageRules.mitigate(0, 2), 0, "brak obrażeń zostaje brakiem")


func test_physical_and_magic_defense_split_by_element() -> void:
	var target := _battler()
	target.stats.defense = 10
	target.stats.magic_defense = 0
	var attacker := _battler(4)
	assert_eq(BattleRules.strike(attacker, target, null, _rng(1)).damage, 2, "zwykły cios: Obrona")
	assert_eq(BattleRules.strike(attacker, target, _skill(), _rng(1)).damage, 4, "umiejętność bez żywiołu: Obrona")
	assert_eq(BattleRules.strike(attacker, target, _skill(Element.Kind.FIRE), _rng(1)).damage, 8, "żywioł: Obrona magiczna 0")


func test_power_boosts_skills_only() -> void:
	var attacker := _battler(10)
	attacker.stats.power = 4
	assert_eq(attacker.roll_damage(null, _rng(1)), 10, "Moc nie działa na zwykły atak")
	assert_eq(attacker.roll_damage(_skill(Element.Kind.NONE, 1.0), _rng(1)), 12, "+5% za punkt Mocy")


func test_luck_chances_are_capped() -> void:
	assert_eq(DamageRules.crit_chance(5), 5.0)
	assert_eq(DamageRules.dodge_chance(5), 2.5)
	assert_eq(DamageRules.crit_chance(90), DamageRules.CHANCE_CAP)
	assert_eq(DamageRules.dodge_chance(90), DamageRules.CHANCE_CAP)
	assert_false(DamageRules.happens(0.0, _rng(1)))
	assert_true(DamageRules.happens(100.0, _rng(1)))


func test_lucky_attacker_lands_criticals() -> void:
	var attacker := _battler(4)
	attacker.stats.luck = 25
	var crits := 0
	var rng := _rng(3)
	for i in 200:
		var hit := BattleRules.strike(attacker, _battler(), null, rng)
		if hit.critical:
			crits += 1
			assert_eq(hit.damage, 6, "krytyk × 1.5")
		else:
			assert_eq(hit.damage, 4)
	assert_true(crits > 20 and crits < 80, "około 25%% krytyków, jest %d" % crits)


func test_lucky_target_dodges_but_not_crux() -> void:
	var attacker := _battler(4)
	var crux := _skill()
	attacker.stats.crux_skill = crux
	var target := _battler()
	target.stats.luck = 50
	var rng := _rng(5)
	var dodged := 0
	for i in 200:
		var hit := BattleRules.strike(attacker, target, null, rng)
		if hit.dodged:
			dodged += 1
			assert_eq(hit.damage, 0)
		assert_false(BattleRules.strike(attacker, target, crux, rng).dodged, "Crux zawsze trafia")
	assert_true(dodged > 20 and dodged < 80, "około 25%% uników, jest %d" % dodged)


func test_faster_moves_first_ties_keep_heroes_ahead() -> void:
	var hero := _battler()
	hero.stats.speed = 3
	var quick := _battler()
	quick.stats.speed = 5
	var slow := _battler()
	slow.stats.speed = 3
	var party: Array[Battler] = [hero]
	var enemies: Array[Battler] = [slow, quick]
	assert_eq(TurnOrder.round(party, enemies), [quick, hero, slow] as Array[Battler])


func test_stats_grow_by_profile_and_items() -> void:
	var hero := _battler()
	hero.stats.defense = 2
	hero.stats.defense_per_level = 1.0
	hero.stats.speed = 5
	hero.stats.speed_per_level = 0.5
	hero.level = 4
	assert_eq(hero.defense(), 5)
	assert_eq(hero.speed(), 6, "+0.5 na poziom: 3 poziomy to +1")
	var ring := Item.new()
	ring.slot = Item.Slot.WEAPON
	ring.defense_bonus = 3
	ring.luck_bonus = 2
	hero.equipment.weapon = ring
	assert_eq(hero.defense(), 8)
	assert_eq(hero.luck(), 2)


func test_prologue_values_keep_old_balance() -> void:
	var hero := Battler.new(load("res://data/battlers/hero.tres"))
	var slime := Battler.new(load("res://data/battlers/slime.tres"))
	var king := Battler.new(load("res://data/battlers/king_slime.tres"))
	var party: Array[Battler] = [hero]
	var enemies: Array[Battler] = [slime, king]
	assert_eq(TurnOrder.round(party, enemies), [hero, slime, king] as Array[Battler], "bohater rusza się pierwszy")
	assert_eq(DamageRules.mitigate(3, hero.defense()), 3, "najmocniejszy cios slime'a nie słabnie")
	assert_eq(DamageRules.mitigate(5, king.defense()), 4, "King Slime trochę twardszy")
