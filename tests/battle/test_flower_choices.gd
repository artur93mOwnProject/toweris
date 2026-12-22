extends TestCase
## Testy kwiatu walki: komendy zamknięte, gdy nie ma czego wybrać; umiejętności na liście pogrupowane po płatkach.

const CLEAVE := preload("res://data/skills/cleave.tres")
const POTION := preload("res://data/items/potion.tres")
const FIREWOOD := preload("res://data/items/firewood.tres")


func _hero() -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = 10
	return Battler.new(stats)


func test_attack_and_defend_are_always_open() -> void:
	var hero := _hero()
	for command in [BattleCommand.Kind.ATTACK, BattleCommand.Kind.DEFEND]:
		assert_true(FlowerChoices.is_command_open(command, hero, null))


func test_skills_open_after_learning_one() -> void:
	var hero := _hero()
	assert_false(FlowerChoices.is_command_open(BattleCommand.Kind.SKILLS, hero, null))
	hero.learn(CLEAVE)
	assert_true(FlowerChoices.is_command_open(BattleCommand.Kind.SKILLS, hero, null))


func test_equip_needs_a_bag() -> void:
	var hero := _hero()
	assert_false(FlowerChoices.is_command_open(BattleCommand.Kind.EQUIP, hero, null))
	assert_true(FlowerChoices.is_command_open(BattleCommand.Kind.EQUIP, hero, Inventory.new()))


func test_items_open_with_something_to_use() -> void:
	var hero := _hero()
	var bag := Inventory.new()
	assert_false(FlowerChoices.is_command_open(BattleCommand.Kind.ITEMS, hero, null))
	bag.add(FIREWOOD)
	assert_false(FlowerChoices.is_command_open(BattleCommand.Kind.ITEMS, hero, bag), "drewna nie da się użyć")
	bag.add(POTION)
	assert_true(FlowerChoices.is_command_open(BattleCommand.Kind.ITEMS, hero, bag))
	bag.remove(POTION)
	assert_false(FlowerChoices.is_command_open(BattleCommand.Kind.ITEMS, hero, bag), "ostatnia sztuka zużyta")


func test_flee_has_no_petal() -> void:
	assert_false(BattleCommand.NAMES.values().has("CMD_FLEE"), "ucieczka to przytrzymanie Q+E")


func test_attack_is_first_on_the_flower() -> void:
	assert_eq(BattleCommand.ORDER[0], BattleCommand.Kind.ATTACK)
	assert_eq(BattleCommand.ORDER.size(), 5)


func test_skill_list_is_grouped_by_petal() -> void:
	var hero := _hero()
	var vine := Skill.new()
	vine.petal = Petal.Kind.ROOT
	hero.learn(vine)
	hero.learn(CLEAVE)
	var guard := Skill.new()
	guard.petal = Petal.Kind.SHIELD
	hero.learn(guard)
	assert_eq(FlowerChoices.skills(hero), [CLEAVE, guard, vine] as Array[Skill], "Ostrze, Tarcza, Wiatr")
	assert_eq(FlowerChoices.skills(_hero()), [] as Array[Skill])


func test_command_texts_are_translated() -> void:
	for key in BattleCommand.NAMES.values() + BattleCommand.CLOSED_TEXT.values():
		assert_translated(key)


func test_only_prepared_skills_are_in_battle() -> void:
	var hero := _hero()
	hero.learn(CLEAVE)
	hero.skills.place(CLEAVE.petal, 0, 0, null, 0)
	assert_eq(FlowerChoices.skills(hero).size(), 0, "odłożona poza walką")
	assert_false(FlowerChoices.is_command_open(BattleCommand.Kind.SKILLS, hero, null))
