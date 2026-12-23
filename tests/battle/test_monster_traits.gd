extends TestCase
## Charaktery potworów: trujące zarodniki grzybka i twarda skóra dzika.

const HERO := preload("res://data/battlers/hero.tres")
const MUSHROOM := preload("res://data/battlers/mushroom.tres")
const BOAR := preload("res://data/battlers/boar.tres")

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 5


func test_spores_poison_and_bracing_only_weakens_it() -> void:
	var open_hero := Battler.new(HERO)
	var braced := Battler.new(HERO)
	braced.defend()
	var mushroom := Battler.new(MUSHROOM)
	assert_true(BattleRules.heavy_strike(mushroom, open_hero, rng).poisoned)
	var hit := BattleRules.heavy_strike(mushroom, braced, rng)
	assert_false(hit.broke_stance, "obrona nie przełamuje grzybka")
	assert_false(mushroom.is_broken())
	assert_eq(braced.status.value(StatusSet.Kind.POISONED), ceilf(MUSHROOM.heavy.poison / 2.0))


func test_poison_ticks_three_times_and_never_knocks_out() -> void:
	var hero := Battler.new(HERO)
	hero.status.add(StatusSet.Kind.POISONED, 3, 4)
	var lost := 0
	for i in 5:
		lost += BattleRules.poison_tick(hero)
		hero.status.end_turn()
	assert_eq(lost, 12)
	hero.status.add(StatusSet.Kind.POISONED, 3, 4)
	hero.hp = 2
	BattleRules.poison_tick(hero)
	assert_eq(hero.hp, 1)


func test_boar_hide_is_tough_until_broken() -> void:
	var boar := Battler.new(BOAR)
	assert_true(boar.defense() > 0)
	var hero := Battler.new(HERO)
	hero.defend()
	assert_true(BattleRules.heavy_strike(boar, hero, rng).broke_stance)
	assert_eq(boar.defense(), 0)


func test_hints_are_translated() -> void:
	for file in ResourceLoader.list_directory("res://data/moves/"):
		assert_translated((load("res://data/moves/" + file) as EnemyMove).hint, file)
