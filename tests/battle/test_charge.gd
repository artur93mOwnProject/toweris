extends TestCase
## Zamiary potworów: szykowanie mocnego ciosu, przełamanie osłoną albo sidłami, mnożnik obrażeń.

const HERO := preload("res://data/battlers/hero.tres")
const SLIME := preload("res://data/battlers/slime.tres")
const KING := preload("res://data/battlers/king_slime.tres")
const SNARE := preload("res://data/skills/snare.tres")

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 1


func test_charge_then_release_then_rest() -> void:
	var charge := Charge.new(_certain_move())
	assert_eq(charge.next(rng), Charge.Action.CHARGE)
	assert_true(charge.charging)
	assert_eq(charge.next(rng), Charge.Action.RELEASE)
	assert_eq(charge.next(rng), Charge.Action.ATTACK, "po mocnym ciosie zwykła tura")
	assert_eq(charge.next(rng), Charge.Action.CHARGE)


func test_shattered_enemy_loses_one_turn_and_recovers_after_it() -> void:
	var charge := Charge.new(_certain_move())
	charge.next(rng)
	charge.shatter()
	assert_false(charge.charging)
	assert_eq(charge.next(rng), Charge.Action.SKIP)
	assert_true(charge.broken, "do następnej akcji dostaje mocniej")
	assert_eq(charge.next(rng), Charge.Action.CHARGE)
	assert_false(charge.broken)


func test_defending_halves_heavy_blow_and_breaks_the_enemy() -> void:
	var open_hero := Battler.new(HERO)
	var braced := Battler.new(HERO)
	braced.defend()
	var first := BattleRules.heavy_strike(Battler.new(SLIME), open_hero, rng)
	var slime := Battler.new(SLIME)
	var second := BattleRules.heavy_strike(slime, braced, rng)
	assert_false(first.broke_stance)
	assert_true(second.broke_stance)
	assert_true(slime.is_broken())
	assert_true(second.damage < first.damage, "osłona łagodzi cios")
	assert_eq(EnemyIntent.kind(slime), EnemyIntent.Kind.BROKEN)


func test_heavy_blow_takes_a_big_part_of_hero_hp() -> void:
	for stats: BattlerStats in [SLIME, KING]:
		var hero := Battler.new(HERO)
		var hit := BattleRules.heavy_strike(Battler.new(stats), hero, rng)
		assert_true(hit.damage >= hero.max_hp() / 4, "%s: %d" % [stats.display_name, hit.damage])


func test_snare_cancels_the_charge_and_breaks_armour() -> void:
	var king := Battler.new(KING)
	king.charge.next(rng)
	assert_eq(EnemyIntent.kind(king), EnemyIntent.Kind.CHARGE)
	SkillAction.apply(Battler.new(HERO), SNARE, [king] as Array[Battler])
	assert_true(king.is_broken())
	assert_false(king.has_guard_up(), "przełamanie rozbija pancerz")
	assert_false(king.status.has(StatusSet.Kind.SNARED), "nie traci dwóch tur")


func test_move_announcements_are_translated() -> void:
	for file in ResourceLoader.list_directory("res://data/moves/"):
		assert_translated((load("res://data/moves/" + file) as EnemyMove).announce, file)


func _certain_move() -> EnemyMove:
	var move := EnemyMove.new()
	move.chance = 1.0
	return move
