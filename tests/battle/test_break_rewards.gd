extends TestCase
## Nagrody za dobrą odpowiedź i umiejętności pod zamiary: Crux za przełamanie, SP po walce,
## Postawa obronna lepsza od Obrony, Podwójne cięcie mocniejsze na przełamanego.

const HERO := preload("res://data/battlers/hero.tres")
const SLIME := preload("res://data/battlers/slime.tres")
const SNARE := preload("res://data/skills/snare.tres")
const STANCE := preload("res://data/skills/guard_stance.tres")
const TWIN := preload("res://data/skills/twin_cut.tres")

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 3


func test_snaring_a_charge_fills_half_of_crux() -> void:
	var hero := Battler.new(HERO)
	var slime := Battler.new(SLIME)
	slime.charge.charging = true
	SkillAction.apply(hero, SNARE, [slime] as Array[Battler])
	assert_eq(hero.crux.value, CruxGauge.BREAK_BONUS)


func test_bracing_a_heavy_blow_fills_crux() -> void:
	var hero := Battler.new(HERO)
	hero.defend()
	BattleRules.heavy_strike(Battler.new(SLIME), hero, rng)
	assert_true(hero.crux.value >= CruxGauge.BREAK_BONUS)


func test_sp_returns_after_battle_but_hp_does_not() -> void:
	var hero := Battler.new(HERO)
	hero.sp = 0
	hero.hp = 5
	BattleRules.restore_sp([hero] as Array[Battler])
	assert_eq(hero.sp, hero.max_sp())
	assert_eq(hero.hp, 5)


func test_guard_stance_blocks_more_than_defend() -> void:
	var defending := Battler.new(HERO)
	defending.defend()
	var stance := Battler.new(HERO)
	SkillAction.apply(stance, STANCE, [stance] as Array[Battler])
	var plain := Battler.new(HERO)
	for hero: Battler in [plain, defending, stance]:
		rng.seed = 3
		BattleRules.heavy_strike(Battler.new(SLIME), hero, rng)
	assert_true(stance.hp > defending.hp and defending.hp > plain.hp, "%d %d %d" % [stance.hp, defending.hp, plain.hp])


func test_twin_cut_hits_broken_foe_harder() -> void:
	var normal := _twin_damage(false)
	var broken := _twin_damage(true)
	assert_true(broken >= roundi(normal * 1.7), "%d wobec %d" % [broken, normal])
	assert_true(SkillInfo.traits(TWIN).has(SkillInfo.TRAIT_FINISHER))


func test_twin_cut_is_the_best_finisher() -> void:
	var cleave: Skill = load("res://data/skills/cleave.tres")
	assert_true(TWIN.power * TWIN.broken_bonus > cleave.power * cleave.broken_bonus)


func _twin_damage(broken: bool) -> int:
	var total := 0
	rng.seed = 3
	for i in 200:
		var slime := Battler.new(SLIME)
		slime.hp = 1000  # bez obcinania obrażeń do resztki HP
		slime.charge.broken = broken
		total += BattleRules.strike(Battler.new(HERO), slime, TWIN, rng).damage
	return total
