extends TestCase
## Dwie próby kandydatów: młot uczy, że zamach przerywa mocny cios; łucznik każe czytać, który cios szykuje.
## Przegrana nic nie kosztuje, ale próba jest zaliczona dopiero po wygranej.

const HAMMER := preload("res://data/battlers/candidate_hammer.tres")
const ARCHER := preload("res://data/battlers/candidate_archer.tres")
const KNIFE := preload("res://data/moves/candidate_knife.tres")
const ARROW := preload("res://data/moves/candidate_arrow.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")
const EMBER := preload("res://data/skills/ember_slash.tres")
const GUARD_STANCE := preload("res://data/skills/guard_stance.tres")
const SNARE := preload("res://data/skills/snare.tres")
const POTION := preload("res://data/items/potion.tres")
const DEMO_END_LEVEL := 6  ## najniższy poziom, z którym gracz kończy demo (tools/sim_battle.gd, rozdział Kohaku)
const SHOP_GEAR: Array[String] = ["wooden_shield", "leather_cap", "leather_jerkin", "leather_boots"]
const FIGHTS := 300

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 3


func _rate(stats: BattlerStats, style: BattleSim.Style, care := 1.0, dressed := false) -> float:
	var sim := BattleSim.new()
	if dressed:
		sim.gear.assign(SHOP_GEAR.map(SaveAssets.item))
	sim.rng.seed = 7
	sim.care = care
	return sim.win_rate([stats], style, DEMO_END_LEVEL, FIGHTS)


func _charging(stats: BattlerStats, move: EnemyMove) -> Battler:
	var rival := Battler.new(stats)
	rival.charge.move = move
	rival.charge.charging = true
	return rival


## Jak często cios `skill` przerywa szykowany `move` (0–1).
func _interrupts(stats: BattlerStats, move: EnemyMove, skill: Skill) -> float:
	var hero := BattleSim.hero_at(DEMO_END_LEVEL)
	var count := 0
	for i in FIGHTS:
		count += int(BattleRules.strike(hero, _charging(stats, move), skill, rng).interrupted)
	return float(count) / FIGHTS


func test_strong_blow_stops_hammer_and_arrow_but_not_the_knife() -> void:
	for skill: Skill in [CLEAVE, EMBER]:
		assert_true(_interrupts(HAMMER, HAMMER.heavy, skill) >= 0.85, "młot: %s" % skill.display_name)
		assert_true(_interrupts(ARCHER, ARROW, skill) >= 0.8, "strzała: %s" % skill.display_name)
		assert_eq(_interrupts(ARCHER, KNIFE, skill), 0.0, "skok z nożem")


func test_plain_attack_rarely_stops_anything() -> void:
	assert_true(_interrupts(HAMMER, HAMMER.heavy, null) <= 0.15, "młot")
	assert_true(_interrupts(ARCHER, ARROW, null) <= 0.15, "strzała")


func test_defence_breaks_only_the_knife() -> void:
	for move: EnemyMove in [KNIFE, ARROW]:
		var hero := BattleSim.hero_at(DEMO_END_LEVEL)
		hero.defend()
		assert_eq(BattleRules.heavy_strike(_charging(ARCHER, move), hero, rng).broke_stance, move == KNIFE)


func test_arrow_pierces_every_guard() -> void:
	assert_false(ARROW.is_answered_by_brace())
	var damage := {}
	for guard: String in ["open", "defend", "stance"]:
		rng.seed = 3
		var hero := BattleSim.hero_at(DEMO_END_LEVEL)
		if guard == "defend":
			hero.defend()
		elif guard == "stance":
			SkillAction.apply(hero, GUARD_STANCE, [hero])
		damage[guard] = BattleRules.heavy_strike(_charging(ARCHER, ARROW), hero, rng).damage
	assert_eq(damage.defend, damage.open, "Obrona nic nie daje")
	assert_eq(damage.stance, damage.open, "Postawa obronna też")


func test_snares_hold_the_knife_and_the_hammer_but_not_the_bow() -> void:
	var hero := BattleSim.hero_at(DEMO_END_LEVEL)
	for data: Array in [[HAMMER, HAMMER.heavy, true], [ARCHER, KNIFE, true], [ARCHER, ARROW, false]]:
		var rival := _charging(data[0], data[1])
		assert_eq(SkillAction.is_wasted(SNARE, rival), not data[2])
		SkillAction.apply(hero, SNARE, [rival])
		assert_eq(rival.is_broken(), data[2])
		assert_eq(rival.is_charging(), not data[2])
		assert_false(rival.status.has(StatusSet.Kind.SNARED), "tury nie traci w żadnym z tych przypadków")


func test_archer_uses_both_tells_and_they_look_different() -> void:
	var archer := Battler.new(ARCHER)
	var seen := {}
	for i in 100:
		if archer.charge.next(rng) == Charge.Action.CHARGE:
			seen[archer.charge.move] = true
	assert_eq(seen.size(), 2, "raz nóż, raz łuk")
	assert_true(KNIFE.icon != ARROW.icon, "różne ikony zamiaru")
	assert_true(ARROW.look.is_ranged(), "strzała leci, nie doskakuje")


func test_attentive_player_wins_both() -> void:
	assert_true(_rate(HAMMER, BattleSim.Style.SAVE_SKILL) >= 0.85, "młot")
	assert_true(_rate(ARCHER, BattleSim.Style.SAVE_SKILL) >= 0.6, "łucznik")


func test_second_trial_is_clearly_harder() -> void:
	for care: float in [1.0, 0.8, 0.6]:
		assert_true(_rate(HAMMER, BattleSim.Style.SAVE_SKILL, care) > _rate(ARCHER, BattleSim.Style.SAVE_SKILL, care) + 0.08,
				"zauważa %d%% zapowiedzi" % roundi(care * 100.0))


func test_one_answer_to_everything_loses() -> void:
	for style: BattleSim.Style in [BattleSim.Style.ATTACK, BattleSim.Style.ALWAYS_BRACE]:
		assert_true(_rate(HAMMER, style) <= 0.1, "młot, styl %d" % style)
	assert_true(_rate(HAMMER, BattleSim.Style.SPAM) <= 0.5, "młot: cięcie w kółko kończy SP przed kolejnym zamachem")
	for style: BattleSim.Style in [BattleSim.Style.ATTACK, BattleSim.Style.ALWAYS_BRACE, BattleSim.Style.SPAM, BattleSim.Style.ALWAYS_STRONG,
			BattleSim.Style.ALWAYS_SNARE]:
		assert_true(_rate(ARCHER, style) <= 0.4, "łucznik, styl %d" % style)
		assert_true(_rate(ARCHER, style, 1.0, true) <= 0.5, "łucznik, styl %d, bohater w pełnym ekwipunku" % style)


func test_trial_counts_only_when_won() -> void:
	var trial := FightTerms.new(false, true)
	assert_true(trial.is_free(), "przegrana nic nie kosztuje")
	assert_true(trial.is_done(true))
	assert_false(trial.is_done(false), "do powtórzenia")
	assert_false(trial.allows_fleeing(true))


func test_trial_is_one_on_one_without_the_bag() -> void:
	var party: Array[Battler] = [BattleSim.hero_at(1), BattleSim.hero_at(1)]
	var bag := Inventory.new()
	bag.add(POTION)
	var trial := FightTerms.new(false, true)
	assert_eq(trial.fighters(party), [party[0]] as Array[Battler])
	assert_true(trial.bag(bag) == null, "plecak zamknięty")
	var plain := FightTerms.new()
	assert_eq(plain.fighters(party), party)
	assert_eq(plain.bag(bag), bag)
	assert_true(plain.allows_fleeing(true))
	assert_false(plain.is_free() or plain.is_done(false))


func test_camp_duel_keeps_its_terms() -> void:
	var spar := FightTerms.new(true)
	assert_true(spar.is_free() and spar.is_done(false), "liczy się bez względu na wynik")
	assert_eq(spar.fighters([BattleSim.hero_at(1), BattleSim.hero_at(1)]).size(), 2)


func test_words_after_a_lost_trial_differ() -> void:
	var rule := TalkRule.new()
	rule.after_duel = Dialogue.new()
	assert_eq(rule.words_after_duel(false), rule.after_duel, "bez osobnej kwestii zawsze ta sama")
	rule.duel_lost = Dialogue.new()
	assert_eq(rule.words_after_duel(false), rule.duel_lost)
	assert_eq(rule.words_after_duel(true), rule.after_duel)


func test_scenes_and_dev_starts_are_ready() -> void:
	for data: Array in [["candidate_hammer", "--trial1"], ["candidate_archer", "--trial2"]]:
		var scene: PackedScene = load("res://scenes/monsters/%s.tscn" % data[0])
		var rival := scene.instantiate()
		assert_true(rival.get("trial"), data[0])
		assert_eq(rival.get("defeat_flag"), "%s_beaten" % data[0])
		rival.free()
		assert_eq(DevStart.from_args(PackedStringArray([data[1]])).monsters, [scene] as Array[PackedScene])
	assert_true(DevStart.from_args(PackedStringArray(["--asebi"])).flags.has("asebi_joined"))


func test_new_texts_are_translated() -> void:
	for stats: BattlerStats in [HAMMER, ARCHER]:
		assert_translated(stats.display_name)
	for move: EnemyMove in [HAMMER.heavy, KNIFE, ARROW]:
		assert_translated(move.announce)
		assert_translated(move.hint)
	assert_translated("BATTLE_SNARE_WASTED")
