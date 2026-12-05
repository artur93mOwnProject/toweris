extends TestCase
## Testy menu-kwiatu: Ostrze zawsze ma atak, płatki bez umiejętności są zamknięte, pąk z ekwipunkiem na końcu.

const CLEAVE := preload("res://data/skills/cleave.tres")


func _hero() -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = 10
	return Battler.new(stats)


func test_blade_starts_with_plain_attack() -> void:
	var hero := _hero()
	assert_eq(FlowerChoices.actions(Petal.Kind.BLADE, hero), [null] as Array[Skill])
	hero.learn(CLEAVE)
	assert_eq(FlowerChoices.actions(Petal.Kind.BLADE, hero), [null, CLEAVE] as Array[Skill], "Cleave jest w Ostrzu")


func test_petals_without_actions_are_buds() -> void:
	var hero := _hero()
	assert_true(FlowerChoices.is_open(Petal.Kind.BLADE, hero))
	for kind in [Petal.Kind.SHIELD, Petal.Kind.ELEMENT, Petal.Kind.SOURCE, Petal.Kind.WIND]:
		assert_false(FlowerChoices.is_open(kind, hero), "%s jeszcze nie rozkwitł" % Petal.NAMES[kind])


func test_learning_a_skill_opens_its_petal() -> void:
	var hero := _hero()
	var gust := Skill.new()
	gust.petal = Petal.Kind.WIND
	hero.learn(gust)
	assert_true(FlowerChoices.is_open(Petal.Kind.WIND, hero))
	assert_eq(FlowerChoices.actions(Petal.Kind.WIND, hero), [gust] as Array[Skill], "bez zwykłego ataku poza Ostrzem")


func test_bud_with_equipment_comes_last() -> void:
	var slots := FlowerChoices.slots(true)
	assert_eq(slots.size(), 6)
	assert_eq(slots[0], Petal.Kind.BLADE, "Ostrze na górze, od niego startuje wybór")
	assert_eq(slots.back(), FlowerChoices.BUD)
	assert_true(FlowerChoices.is_open(FlowerChoices.BUD, _hero()))
	assert_eq(FlowerChoices.slots(false).size(), 5, "bez plecaka nie ma pąka")
