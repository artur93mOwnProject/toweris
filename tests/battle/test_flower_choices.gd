extends TestCase
## Testy kwiatu walki: komendy zamknięte, gdy nie ma czego wybrać; płatki umiejętności rozkwitają po nauce.

const CLEAVE := preload("res://data/skills/cleave.tres")


func _hero() -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = 10
	return Battler.new(stats)


func test_attack_and_defend_are_always_open() -> void:
	var hero := _hero()
	for command in [BattleCommand.Kind.ATTACK, BattleCommand.Kind.DEFEND]:
		assert_true(FlowerChoices.is_command_open(command, hero, false, false))


func test_skills_open_after_learning_one() -> void:
	var hero := _hero()
	assert_false(FlowerChoices.is_command_open(BattleCommand.Kind.SKILLS, hero, true, true))
	hero.learn(CLEAVE)
	assert_true(FlowerChoices.is_command_open(BattleCommand.Kind.SKILLS, hero, true, true))


func test_items_need_a_bag_and_flee_needs_permission() -> void:
	var hero := _hero()
	assert_false(FlowerChoices.is_command_open(BattleCommand.Kind.ITEMS, hero, false, true))
	assert_true(FlowerChoices.is_command_open(BattleCommand.Kind.ITEMS, hero, true, true))
	assert_false(FlowerChoices.is_command_open(BattleCommand.Kind.FLEE, hero, true, false), "zasadzka, boss")
	assert_true(FlowerChoices.is_command_open(BattleCommand.Kind.FLEE, hero, true, true))


func test_attack_is_first_on_the_flower() -> void:
	assert_eq(BattleCommand.ORDER[0], BattleCommand.Kind.ATTACK)
	assert_eq(BattleCommand.ORDER.size(), 5)


func test_learning_a_skill_opens_its_petal() -> void:
	var hero := _hero()
	assert_false(FlowerChoices.is_open(Petal.Kind.WIND, hero))
	var gust := Skill.new()
	gust.petal = Petal.Kind.WIND
	hero.learn(gust)
	assert_true(FlowerChoices.is_open(Petal.Kind.WIND, hero))
	assert_eq(FlowerChoices.actions(Petal.Kind.WIND, hero), [gust] as Array[Skill])
	assert_eq(FlowerChoices.first_open(hero), Petal.Kind.WIND)


func test_cleave_lives_in_blade() -> void:
	var hero := _hero()
	hero.learn(CLEAVE)
	assert_eq(FlowerChoices.actions(Petal.Kind.BLADE, hero), [CLEAVE] as Array[Skill])
	assert_eq(FlowerChoices.first_open(hero), Petal.Kind.BLADE)


func test_command_texts_are_translated() -> void:
	for key in BattleCommand.NAMES.values() + BattleCommand.CLOSED_TEXT.values():
		assert_translated(key)
