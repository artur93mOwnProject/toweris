extends TestCase
## Pojedynek w obozie: cienia nie zatrzyma Obrona, tylko jeden mocny cios, więc umiejętność warto zostawić na zapowiedź.

const HOODED := preload("res://data/battlers/hooded.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")
const FIGHTS := 400

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 7


func _rate(style: BattleSim.Style, level: int, care := 1.0) -> float:
	var sim := BattleSim.new()
	sim.rng.seed = 7
	sim.care = care
	return sim.win_rate([HOODED], style, level, FIGHTS)


func test_shadow_ignores_defence_but_not_a_strong_blow() -> void:
	var hero := BattleSim.hero_at(5)
	var girl := Battler.new(HOODED)
	girl.charge.charging = true
	hero.defend()
	assert_false(BattleRules.heavy_strike(girl, hero, rng).broke_stance, "Obrona nie przełamuje")
	girl.charge.charging = true
	var scattered := 0
	for i in 40:
		girl = Battler.new(HOODED)
		girl.charge.charging = true
		BattleRules.strike(hero, girl, CLEAVE, rng)
		scattered += int(not girl.is_charging())
	assert_true(scattered >= 30, "cięcie rozprasza cień (poza unikami): %d/40" % scattered)


func test_patient_player_wins_and_button_masher_does_not() -> void:
	assert_true(_rate(BattleSim.Style.SAVE_SKILL, 4, 0.85) >= 0.65, "poziom 4")
	assert_true(_rate(BattleSim.Style.SAVE_SKILL, 5, 0.85) >= 0.85, "poziom 5")
	assert_true(_rate(BattleSim.Style.ATTACK, 5) <= 0.2, "sam Atak")
	assert_true(_rate(BattleSim.Style.SPAM, 5) < _rate(BattleSim.Style.SAVE_SKILL, 5) - 0.25, "umiejętności bez patrzenia")


func test_duel_costs_hp_even_when_played_well() -> void:
	var sim := BattleSim.new()
	sim.rng.seed = 7
	var share := sim.average_lost([HOODED], BattleSim.Style.SAVE_SKILL, 5, FIGHTS) / BattleSim.hero_at(5).max_hp()
	assert_true(share >= 0.4, "traci %d%% HP" % roundi(share * 100))


func test_beaten_girl_stays_on_her_feet() -> void:
	assert_true(HOODED.rage.stays_down, "człowiek nie rozpada się jak potwór")
	assert_translated(HOODED.rage.announce, "zapowiedź")
