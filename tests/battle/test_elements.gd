extends TestCase
## Testy żywiołów: słabość i odporność zmieniają obrażenia, bestiariusz odkrywa je po trafieniu.


func _slime() -> BattlerStats:
	var stats := BattlerStats.new()
	stats.display_name = "NAME_SLIME"
	stats.max_hp = 100
	stats.damage_min = 1
	stats.damage_max = 1
	stats.weak_to = [Element.Kind.FIRE]
	stats.resists = [Element.Kind.WATER]
	return stats


func _skill(element: Element.Kind) -> Skill:
	var skill := Skill.new()
	skill.element = element
	return skill


func test_affinity_reads_weak_and_resist() -> void:
	var stats := _slime()
	assert_eq(Element.affinity(stats, Element.Kind.FIRE), Element.Affinity.WEAK)
	assert_eq(Element.affinity(stats, Element.Kind.WATER), Element.Affinity.RESIST)
	assert_eq(Element.affinity(stats, Element.Kind.EARTH), Element.Affinity.NORMAL)
	assert_eq(Element.affinity(stats, Element.Kind.NONE), Element.Affinity.NORMAL)


func test_apply_scales_damage_but_keeps_a_hit() -> void:
	assert_eq(Element.apply(10, Element.Affinity.WEAK), 15)
	assert_eq(Element.apply(10, Element.Affinity.RESIST), 5)
	assert_eq(Element.apply(1, Element.Affinity.RESIST), 1, "trafienie zostaje trafieniem")
	assert_eq(Element.apply(0, Element.Affinity.WEAK), 0)


func test_strike_uses_element_of_skill() -> void:
	var hero_stats := BattlerStats.new()
	hero_stats.max_hp = 10
	hero_stats.damage_min = 10
	hero_stats.damage_max = 10
	var hero := Battler.new(hero_stats)
	var rng := RandomNumberGenerator.new()
	var fire := BattleRules.strike(hero, Battler.new(_slime()), _skill(Element.Kind.FIRE), rng)
	assert_eq(fire.damage, 15)
	assert_eq(fire.affinity, Element.Affinity.WEAK)
	var water := BattleRules.strike(hero, Battler.new(_slime()), _skill(Element.Kind.WATER), rng)
	assert_eq(water.damage, 5)
	var plain := BattleRules.strike(hero, Battler.new(_slime()), null, rng)
	assert_eq(plain.damage, 10, "zwykły atak bez żywiołu")


func test_bestiary_hides_until_revealed() -> void:
	var bestiary := Bestiary.new()
	var stats := _slime()
	assert_eq(bestiary.hint(stats, Element.Kind.FIRE), Element.Affinity.NORMAL, "jeszcze nie wiadomo")
	bestiary.reveal(stats, Element.Kind.FIRE)
	assert_eq(bestiary.hint(stats, Element.Kind.FIRE), Element.Affinity.WEAK)
	assert_eq(bestiary.hint(stats, Element.Kind.WATER), Element.Affinity.NORMAL, "woda wciąż nieznana")
	bestiary.reveal(stats, Element.Kind.NONE)
	assert_false(bestiary.knows(stats, Element.Kind.NONE))


func test_bestiary_counts_kind_not_single_monster() -> void:
	var bestiary := Bestiary.new()
	var a := _slime()
	var b := _slime()  # inny obiekt, ta sama nazwa (bez pliku)
	bestiary.reveal(a, Element.Kind.FIRE)
	assert_true(bestiary.knows(b, Element.Kind.FIRE))
