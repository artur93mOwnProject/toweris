extends TestCase
## Testy kwiatu umiejętności: nauka zależna od etapu bloomu, znane bez limitu, rangi za coraz więcej punktów, ranga wzmacnia obrażenia.

const CLEAVE := preload("res://data/skills/cleave.tres")

var hero: Battler


func before_each() -> void:
	var stats := BattlerStats.new()
	stats.max_hp = 30
	stats.damage_min = 10
	stats.damage_max = 10
	hero = Battler.new(stats)


func _blade(name: String) -> Skill:
	var skill := Skill.new()
	skill.display_name = name
	skill.petal = Petal.Kind.BLADE
	return skill


func test_higher_stage_skill_needs_bloom() -> void:
	var bud := _blade("bud")
	bud.stage = 2
	assert_false(hero.learn(bud), "nasiono nie nauczy się umiejętności pąka")
	hero.bloom_stage = 2
	assert_true(hero.learn(bud))
	assert_false(hero.learn(bud), "już znana")


func test_known_skills_have_no_limit() -> void:
	for name in ["a", "b", "c", "d"]:
		assert_true(hero.learn(_blade(name)))
	assert_eq(hero.skills.known.size(), 4)
	assert_eq(hero.skills.prepared.size(), 2, "w kwiecie tyle, ile miejsc na nasionie")


func test_guard_lesson_learnable_with_full_petal() -> void:
	hero.learn(_blade("a"))
	hero.learn(_blade("b"))
	assert_true(hero.can_learn(CLEAVE), "pełny płatek nie blokuje nauki")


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
