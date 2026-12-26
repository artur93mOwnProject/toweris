extends TestCase
## Iskry w walce z bossem: jedna na turę, korzeń podcina szarżę i dymi, w szale Obrona już nie przełamuje.

const BOAR := preload("res://data/battlers/old_boar.tres")

var hero: Battler
var boss: Battler
var field: SparkField


func before_each() -> void:
	hero = BattleSim.hero_at(5)
	boss = Battler.new(BOAR)
	field = SparkField.new(boss)
	field.start_turn()


func test_one_spark_per_turn() -> void:
	assert_eq(field.count(SparkField.Place.HERO), 2)
	assert_true(field.move_to(SparkField.Place.ROOT))
	assert_false(field.move_to(SparkField.Place.FOE), "druga dopiero w następnej turze")
	field.start_turn()
	assert_true(field.move_to(SparkField.Place.FOE))
	assert_eq([field.count(SparkField.Place.HERO), field.count(SparkField.Place.FOE), field.count(SparkField.Place.ROOT)], [0, 1, 1])
	field.start_turn()
	field.move_to(SparkField.Place.HERO)
	assert_eq(field.count(SparkField.Place.ROOT), 1, "do bohatera wraca najpierw iskra z bossa")


func test_sparks_near_hero_make_blows_stronger() -> void:
	assert_eq(field.hero_bonus(), BOAR.arena.hero_bonus * 2)
	field.move_to(SparkField.Place.ROOT)
	assert_eq(field.hero_bonus(), BOAR.arena.hero_bonus)


func test_spark_on_boss_burns_through_armour() -> void:
	assert_eq(field.burn(hero, boss), 0)
	field.move_to(SparkField.Place.FOE)
	assert_true(boss.has_guard_up() and field.burn(hero, boss) > 0)


func test_root_trips_the_charge_and_then_rests() -> void:
	assert_false(field.trip(hero, boss), "bez iskry korzeń nic nie robi")
	field.move_to(SparkField.Place.ROOT)
	boss.charge.charging = true
	assert_true(field.trip(hero, boss) and boss.is_broken())
	assert_eq(field.count(SparkField.Place.HERO), 2, "iskra wraca")
	field.start_turn()
	assert_false(field.can_move_to(SparkField.Place.ROOT))
	for i in BOAR.arena.root_rest:
		field.start_round()
	assert_true(field.can_move_to(SparkField.Place.ROOT))


func test_rage_starts_once_below_half_and_shakes_off_fire() -> void:
	field.move_to(SparkField.Place.FOE)
	assert_false(field.enrage(boss), "zdrowy")
	boss.hp = boss.max_hp() / 2
	assert_true(field.enrage(boss))
	assert_false(field.enrage(boss), "tylko raz")
	assert_eq(field.count(SparkField.Place.FOE), 0)
	assert_false(boss.charge.move.breaks_on_brace, "w szale Obrona nie przełamuje")


func test_one_mighty_blow_does_not_skip_the_rage() -> void:
	boss.take_damage(boss.max_hp() * 2)
	assert_eq(boss.hp, boss.max_hp() / 2)
	field.enrage(boss)
	boss.take_damage(boss.max_hp())
	assert_false(boss.is_alive(), "w szale już można go pokonać")


func test_blows_still_hurt_a_boss_that_charged_or_lay_broken() -> void:
	for broken: bool in [false, true]:
		before_each()
		boss.charge.charging = true
		if broken:
			boss.break_stance(hero)
		boss.take_damage(boss.max_hp())
		assert_true(field.enrage(boss) and not boss.is_charging())
		assert_eq(boss.is_broken(), broken, "przewrócony zostaje przewrócony")
		var before := boss.hp
		boss.take_damage(10)
		assert_eq(boss.hp, before - 10)


func test_only_bosses_with_arena_use_sparks() -> void:
	for file in ResourceLoader.list_directory("res://data/battlers/"):
		var stats := load("res://data/battlers/" + file) as BattlerStats
		assert_true(stats.arena == null or stats.is_boss, "%s: zwykłe walki mają być szybkie" % file)


func test_sparks_decide_the_boar_fight() -> void:
	var sim := BattleSim.new()
	sim.care = 0.8
	var rates := {}
	for uses: bool in [false, true]:
		sim.rng.seed = 7
		sim.uses_sparks = uses
		rates[uses] = sim.win_rate([BOAR], BattleSim.Style.READ_SKILL, 5, 400)
	assert_true(rates[true] >= 0.6, "z iskrami wygrywa %d%%" % roundi(rates[true] * 100))
	assert_true(rates[true] >= rates[false] + 0.2, "iskry dają za mało: %s" % rates)
