extends TestCase
## Pojedynek w obozie to próba nie do wygrania: dobrze grający zmusza dziewczynę, żeby przestała się oszczędzać,
## a wtedy kończy ona walkę jednym ciosem. Przegrana nic nie kosztuje.

const HOODED := preload("res://data/battlers/hooded.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")
const POTION := preload("res://data/items/potion.tres")
const FIGHTS := 200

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


func test_nobody_wins_whatever_the_style_and_level() -> void:
	for style: BattleSim.Style in BattleSim.Style.values():
		for level: int in [5, 10, 30]:
			assert_eq(_rate(style, level), 0.0, "styl %d, poziom %d" % [style, level])


func test_good_play_sees_her_stop_holding_back() -> void:
	assert_true(_raged(BattleSim.Style.SAVE_SKILL) >= 0.8, "uważny gracz: %.2f" % _raged(BattleSim.Style.SAVE_SKILL))
	assert_true(_raged(BattleSim.Style.ATTACK) < _raged(BattleSim.Style.SAVE_SKILL), "sam Atak rzadziej")


func test_finisher_cannot_be_stopped() -> void:
	var hero := BattleSim.hero_at(30)
	var girl := Battler.new(HOODED)
	var rage := RageRule.new(girl)
	girl.take_damage(9999)
	assert_true(rage.check(), "połowa HP: koniec oszczędzania")
	girl.take_damage(9999)
	assert_eq(girl.hp, 1, "nie da się jej pokonać")
	while girl.charge.next(rng) != Charge.Action.CHARGE:
		pass
	BattleRules.strike(hero, girl, CLEAVE, rng)
	assert_true(girl.is_charging(), "cięcie nie przerywa")
	hero.defend()
	BattleRules.heavy_strike(girl, hero, rng)
	assert_false(hero.is_alive(), "Obrona nie ratuje nawet na 30. poziomie")


func test_spar_costs_nothing() -> void:
	var bag := Inventory.new()
	for item: Item in [POTION, POTION, BattleSim.AXE]:
		bag.add(item)
	var hero := BattleSim.hero_at(5)
	var spar := Spar.new(bag)
	bag.remove(POTION)
	bag.remove(POTION)
	bag.remove(BattleSim.AXE)
	hero.take_damage(9999)
	spar.settle([hero] as Array[Battler])
	assert_eq(hero.hp, hero.max_hp())
	assert_eq(bag.count(POTION), 2, "zużyte mikstury wracają")
	assert_eq(bag.count(BattleSim.AXE), 0, "ekwipunek zmieniony w walce zostaje zmieniony")


func test_messages_are_translated() -> void:
	for key: String in [HOODED.rage.announce, HOODED.rage.finisher.announce, HOODED.rage.finisher.hint, "BATTLE_SPAR_LOST"]:
		assert_translated(key, "próba")


## Część walk, w których dziewczyna przestaje się oszczędzać (poziom 5).
func _raged(style: BattleSim.Style) -> float:
	var sim := BattleSim.new()
	sim.rng.seed = 7
	sim.care = 0.85
	var raged := 0
	for i in FIGHTS:
		raged += int(sim.fight(BattleSim.hero_at(5), [HOODED], style).raged)
	return float(raged) / FIGHTS
