extends TestCase
## Umiejętności żywiołowe i bloom: bohater rodzi się z ogniem, ogólnych uczy się każdy, żywiołowych tylko
## bloom z tym żywiołem.

const HERO := preload("res://data/battlers/hero.tres")
const SLIME := preload("res://data/battlers/slime.tres")
const MUSHROOM := preload("res://data/battlers/mushroom.tres")
const BOAR := preload("res://data/battlers/boar.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")
const EMBER := preload("res://data/skills/ember_slash.tres")
const FIRE := Element.Kind.FIRE


func _plain_person() -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = 10
	return Battler.new(stats)


func test_hero_is_born_with_a_ready_fire_skill() -> void:
	var hero := Battler.newcomer(HERO)
	assert_eq(hero.skills.prepared, [EMBER] as Array[Skill])
	assert_eq(EMBER.element, FIRE)
	assert_true(hero.can_use(EMBER), "bez broni i od 1. poziomu")


func test_innate_skill_is_learned_once() -> void:
	var hero := Battler.newcomer(HERO)
	hero.learn_innate()
	assert_eq(hero.skills.known.size(), 1)


func test_element_skill_needs_a_bloom_of_that_element() -> void:
	var water := Skill.new()
	water.element = Element.Kind.WATER
	assert_false(_plain_person().learn(EMBER))
	assert_false(Battler.newcomer(HERO).learn(water), "na razie bohater ma tylko ogień")
	assert_true(_plain_person().learn(CLEAVE), "ogólnej uczy się każdy")
	var offer := LessonOffer.new(EMBER, 0, _plain_person())
	assert_eq(offer._blocked(), LessonOffer.OTHER_BLOOM)


func test_fire_hits_weakness_and_shows_it() -> void:
	var hero := Battler.newcomer(HERO)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var hit := BattleRules.strike(hero, Battler.new(MUSHROOM), EMBER, rng)
	assert_eq(hit.affinity, Element.Affinity.WEAK)
	assert_eq(hit.element, FIRE)
	assert_eq(BattleRules.strike(hero, Battler.new(SLIME), EMBER, rng).affinity, Element.Affinity.RESIST)
	assert_true(SkillInfo.traits(EMBER).has("ELEMENT_FIRE"), "karta pokazuje żywioł")
	assert_true(ElementMark.SHAPES.has(FIRE) and Element.COLORS.has(FIRE), "ikona i kolor")


func test_boar_hide_stops_fire_until_broken() -> void:
	var boar := Battler.new(BOAR)
	assert_true(boar.magic_defense() > 0, "ogień nie omija twardej skóry w całości")
	boar.charge.shatter()
	assert_eq(boar.magic_defense(), 0)


func test_sparks_start_together_and_land_on_whole_pixels() -> void:
	var goal := Vector2(13.4, -27.7)
	assert_eq(ElementBurst.spark_position(goal, 0.0), Vector2.ZERO)
	assert_eq(ElementBurst.spark_position(goal, 1.0), goal.round())
	var middle := ElementBurst.spark_position(goal, 0.37)
	assert_eq(middle, middle.round())


func test_name_with_icon_widens_the_battle_list() -> void:
	assert_true(FlowerMenu.element_space(EMBER) > 0.0)
	assert_eq(FlowerMenu.element_space(CLEAVE), 0.0)
