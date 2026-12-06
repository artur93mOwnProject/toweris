extends TestCase
## Testy kwiatu umiejętności: stany miejsc, rangi za coraz więcej punktów, ranga wzmacnia obrażenia.

const TREE := preload("res://data/skill_trees/hero.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")

var hero: Battler


func before_each() -> void:
	var stats := BattlerStats.new()
	stats.max_hp = 30
	stats.attack_min = 10
	stats.attack_max = 10
	hero = Battler.new(stats)


func test_hero_tree_has_two_skills_per_petal_in_seed_ring() -> void:
	for petal in Petal.ORDER:
		var slots := TREE.petal_slots(petal)
		assert_eq(slots.size(), 2, "płatek %d" % petal)
		assert_eq(slots[0].side, 0)


func test_states_follow_knowledge_and_stage() -> void:
	var slot := SkillTreeSlot.new()
	slot.skill = CLEAVE
	assert_eq(SkillTreeRules.state(hero, slot), SkillTreeRules.State.TEACHER)
	slot.stage = 1
	assert_eq(SkillTreeRules.state(hero, slot), SkillTreeRules.State.LOCKED, "kiełek jeszcze zamknięty")
	hero.learn(CLEAVE)
	assert_eq(SkillTreeRules.state(hero, slot), SkillTreeRules.State.KNOWN)


func test_each_rank_costs_more() -> void:
	hero.learn(CLEAVE)
	hero.skill_points = 6
	for expected_cost in [1, 2, 3]:
		assert_eq(SkillTreeRules.next_cost(hero, CLEAVE), expected_cost)
		assert_true(SkillTreeRules.raise(hero, CLEAVE))
	assert_eq(hero.skills.rank(CLEAVE), 3)
	assert_eq(hero.skill_points, 0, "1 + 2 + 3 = 6")
	assert_false(SkillTreeRules.raise(hero, CLEAVE), "maksymalna ranga")


func test_cannot_raise_without_points_or_unknown() -> void:
	hero.skill_points = 5
	assert_false(SkillTreeRules.raise(hero, CLEAVE), "nieznana")
	hero.learn(CLEAVE)
	hero.skill_points = 0
	assert_false(SkillTreeRules.raise(hero, CLEAVE))


func test_rank_raises_damage_range() -> void:
	hero.learn(CLEAVE)
	assert_eq(SkillInfo.damage_range(hero, CLEAVE), Vector2i(20, 20))
	hero.skill_points = 1
	SkillTreeRules.raise(hero, CLEAVE)
	assert_eq(SkillInfo.damage_range(hero, CLEAVE), Vector2i(24, 24), "ranga 1: +20%")


func test_level_up_gives_a_point() -> void:
	hero.gain_xp(Battler.xp_for_level(3))
	assert_eq(hero.skill_points, 2)
