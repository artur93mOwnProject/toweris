extends TestCase
## Testy działań umiejętności bez ciosu i efektów (StatusSet, SkillAction).


func _battler(hp := 30, attack := 10) -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = hp
	stats.damage_min = attack
	stats.damage_max = attack
	return Battler.new(stats)


func _skill(name: String) -> Skill:
	return load("res://data/skills/%s.tres" % name)


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	return rng


func _hit(attacker: Battler, target: Battler) -> int:
	return BattleRules.strike(attacker, target, null, _rng()).damage


func test_status_lasts_for_owner_turns_not_counting_the_cast_turn() -> void:
	var status := StatusSet.new()
	status.add(StatusSet.Kind.PROTECTED, 2, 0.5, true)
	status.end_turn()
	assert_eq(status.turns_left(StatusSet.Kind.PROTECTED), 2, "tura rzucenia się nie liczy")
	status.end_turn()
	status.end_turn()
	assert_false(status.has(StatusSet.Kind.PROTECTED), "po dwóch turach znika")


func test_debuff_on_enemy_counts_its_next_turn() -> void:
	var status := StatusSet.new()
	status.add(StatusSet.Kind.SNARED, 1)
	assert_true(status.has(StatusSet.Kind.SNARED))
	status.end_turn()
	assert_false(status.has(StatusSet.Kind.SNARED))


func test_sapling_strikes_exactly_as_many_times_as_it_lasts() -> void:
	var owner := _battler()
	SkillAction.apply(owner, _skill("sapling"), [owner] as Array[Battler])
	var strikes := 0
	for turn in 6:
		if owner.status.acts(StatusSet.Kind.SAPLING):
			strikes += 1
		owner.status.end_turn()
	assert_eq(strikes, 3)


func test_weaken_mark_protect_and_aura_change_damage() -> void:
	var plain := _hit(_battler(), _battler(100))
	var weak := _battler()
	SkillAction.apply(_battler(), _skill("weaken"), [weak] as Array[Battler])
	assert_eq(_hit(weak, _battler(100)), roundi(plain * 0.7), "osłabiony bije słabiej")
	var marked := _battler(100)
	SkillAction.apply(_battler(), _skill("thorn_mark"), [marked] as Array[Battler])
	assert_eq(_hit(_battler(), marked), roundi(plain * 1.3), "oznaczony dostaje więcej")
	var guarded := _battler(100)
	SkillAction.apply(guarded, _skill("guard_stance"), [guarded] as Array[Battler])
	assert_eq(_hit(_battler(), guarded), roundi(plain * 0.4), "postawa obronna")
	var cheered := _battler()
	SkillAction.apply(cheered, _skill("bloom_aura"), [cheered] as Array[Battler])
	assert_eq(_hit(cheered, _battler(100)), roundi(plain * 1.3), "aura")


func test_mend_heals_third_of_hp_on_most_wounded_without_overheal() -> void:
	var healthy := _battler()
	var hurt := _battler()
	hurt.take_damage(20)
	var party: Array[Battler] = [healthy, hurt]
	var targets := SkillAction.allies_of(healthy, _skill("mend"), party)
	assert_eq(targets, [hurt] as Array[Battler])
	assert_eq(SkillAction.apply(healthy, _skill("mend"), targets), 11)
	assert_eq(SkillAction.apply(healthy, _skill("mend"), [healthy] as Array[Battler]), 0)


func test_twin_cut_splits_power_into_two_hits() -> void:
	var skill := _skill("twin_cut")
	assert_eq(skill.hits, 2)
	var result := BattleRules.strike(_battler(), _battler(100), skill, _rng())
	assert_eq(result.damage, 6, "moc 1.1 na dwa ciosy: po 5,5 z 10, w górę")


func test_every_non_attack_skill_does_something() -> void:
	for file in DirAccess.get_files_at("res://data/skills"):
		if not file.ends_with(".tres"):
			continue
		var skill: Skill = load("res://data/skills/" + file)
		assert_true(skill.is_attack() or skill.has_status or skill.heal_ratio > 0.0, file)
