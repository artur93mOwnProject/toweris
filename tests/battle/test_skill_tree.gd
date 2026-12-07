extends TestCase
## Testy kwiatu umiejętności: miejsca w płatku zależne od etapu bloomu, kolejność w płatku, rangi za coraz więcej punktów, ranga wzmacnia obrażenia.

const CLEAVE := preload("res://data/skills/cleave.tres")

var hero: Battler


func before_each() -> void:
	var stats := BattlerStats.new()
	stats.max_hp = 30
	stats.attack_min = 10
	stats.attack_max = 10
	hero = Battler.new(stats)


func _blade(name: String) -> Skill:
	var skill := Skill.new()
	skill.display_name = name
	skill.petal = Petal.Kind.BLADE
	return skill


func test_capacity_grows_with_bloom_stage() -> void:
	assert_eq(SkillLoadout.capacity(0), 2, "nasiono")
	assert_eq(SkillLoadout.capacity(1), 4, "kiełek")
	assert_eq(SkillLoadout.capacity(3), 8, "rozkwit")


func test_cannot_learn_past_petal_capacity() -> void:
	assert_true(hero.learn(_blade("a")))
	assert_true(hero.learn(_blade("b")))
	var third := _blade("c")
	assert_false(hero.learn(third), "nasiono: 2 miejsca w płatku")
	assert_false(hero.skills.known.has(third))
	hero.bloom_stage = 1
	assert_true(hero.learn(third), "kiełek otwiera kolejne miejsca")
	assert_false(hero.learn(third), "już znana")


func test_petal_skills_put_battle_skills_first() -> void:
	hero.bloom_stage = 1
	var a := _blade("a")
	var b := _blade("b")
	var c := _blade("c")
	for skill in [a, b, c]:
		hero.learn(skill)
	assert_eq(hero.skills.petal_skills(Petal.Kind.BLADE), [a, b, c] as Array[Skill])
	hero.skills.toggle(a)
	hero.skills.toggle(c)
	assert_eq(hero.skills.petal_skills(Petal.Kind.BLADE), [b, c, a] as Array[Skill], "odłożona idzie na koniec")


func test_guard_lesson_needs_room_in_petal() -> void:
	hero.learn(_blade("a"))
	hero.learn(_blade("b"))
	assert_false(hero.can_learn(CLEAVE), "płatek Ostrza pełny na etapie nasiona")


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
