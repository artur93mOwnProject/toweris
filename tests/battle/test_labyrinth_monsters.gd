extends TestCase
## Potwory labiryntu: ćma sypie pyłem w oczy (strąca ją cios z daleka), korzonek karmi stado (przerywają ciosy obu bohaterów).

const MOTH := preload("res://data/battlers/glow_moth.tres")
const ROOTLING := preload("res://data/battlers/rootling.tres")
const DUST := preload("res://data/moves/moth_dust.tres")
const SAP := preload("res://data/moves/rootling_sap.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")
const EMBER := preload("res://data/skills/ember_slash.tres")
const FIGHTS := 200

var rng := RandomNumberGenerator.new()
var hero: Battler
var asebi: Battler


func before_each() -> void:
	rng.seed = 9
	hero = BattleSim.hero_at(7)
	asebi = TeamSim.ASEBI.recruit(hero)


func _charging(stats: BattlerStats) -> Battler:
	var enemy := Battler.new(stats)
	enemy.charge.charging = true
	return enemy


func _hit(by: Battler, target: Battler, skill: Skill = null) -> StrikeResult:
	var result := BattleRules.strike(by, target, skill, rng)
	while result.dodged:
		result = BattleRules.strike(by, target, skill, rng)
	return result


func test_ranged_rule_knows_needles_and_flying_fire() -> void:
	assert_true(RangedRule.is_ranged(asebi, null), "igły lecą")
	assert_false(RangedRule.is_ranged(hero, null), "siekiera nie")
	assert_false(RangedRule.is_ranged(hero, CLEAVE))
	assert_true(RangedRule.is_ranged(hero, EMBER))


func test_only_a_ranged_hit_brings_the_moth_down() -> void:
	var moth := _charging(MOTH)
	_hit(hero, moth)
	assert_true(moth.is_charging(), "siekiera nie dosięga pyłu")
	assert_true(_hit(asebi, moth).interrupted)
	assert_true(moth.is_broken())


func test_dust_blinds_unless_braced() -> void:
	var moth := _charging(MOTH)
	hero.defend()
	assert_false(BattleRules.heavy_strike(moth, hero, rng).blinded)
	hero.defending = false
	assert_true(BattleRules.heavy_strike(moth, hero, rng).blinded)
	assert_true(hero.status.has(StatusSet.Kind.BLINDED))


func test_blind_hero_misses_about_half_the_time() -> void:
	hero.status.add(StatusSet.Kind.BLINDED, DUST.blind_turns, BattleRules.BLIND_MISS)
	var missed := 0
	for i in 400:
		missed += int(BattleRules.strike(hero, Battler.new(ROOTLING), null, rng).missed)
	assert_true(missed > 150 and missed < 250, "pudła: %d/400" % missed)


func test_sap_heals_and_feeds_the_pack() -> void:
	var rootling := _charging(ROOTLING)
	var moth := Battler.new(MOTH)
	moth.hp = 10
	var healed := BattleRules.rally(rootling, [rootling, moth] as Array[Battler])
	assert_eq(healed[moth], roundi(MOTH.max_hp * SAP.rally_heal))
	assert_eq(healed[rootling], 0, "zdrowy nic nie zyskuje")


func test_sap_stops_when_both_hit() -> void:
	var rootling := _charging(ROOTLING)
	_hit(asebi, rootling)
	assert_true(rootling.is_charging())
	assert_true(_hit(hero, rootling).interrupted)


func test_fights_are_fair() -> void:
	var sim := TeamSim.new()
	sim.rng.seed = 4
	for group: Array in [[MOTH], [ROOTLING], [MOTH, ROOTLING], [MOTH, MOTH]]:
		var smart := sim.average(group, TeamSim.Style.SMART, 7, FIGHTS)
		var mash := sim.average(group, TeamSim.Style.MASH, 7, FIGHTS)
		assert_true(smart.won > 0.95, "wygrane %.2f" % smart.won)
		assert_true(smart.lost < mash.lost, "czytanie oszczędza HP: %.0f i %.0f" % [smart.lost, mash.lost])


func test_poses_and_texts_exist() -> void:
	for stats: BattlerStats in [MOTH, ROOTLING]:
		assert_translated(stats.display_name)
		assert_translated(stats.heavy.announce)
		assert_translated(stats.heavy.hint)
		assert_true(stats.battle_frames.has_animation(stats.heavy.pose))
	for key: String in ["BATTLE_SAP_SHARED", "BATTLE_BLINDED", "BATTLE_BLIND_MISS"]:
		assert_translated(key)
