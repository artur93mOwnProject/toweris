extends TestCase
## Potwory sztolni: każdy ma inną dobrą odpowiedź (nietoperz, chrząszcz, pniak, wilk), a cios w słabość
## przerywa szykowanie każdemu.

const HERO := preload("res://data/battlers/hero.tres")
const BAT := preload("res://data/battlers/bat.tres")
const BEETLE := preload("res://data/battlers/beetle.tres")
const STUMP := preload("res://data/battlers/stump.tres")
const WOLF := preload("res://data/battlers/wolf.tres")
const EMBER := preload("res://data/skills/ember_slash.tres")
const FIGHTS := 400
const LEVEL := 3  ## tyle ma gracz, który po prologu powalczył na mapie świata

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 3


func _charging(stats: BattlerStats) -> Battler:
	var enemy := Battler.new(stats)
	enemy.charge.charging = true
	return enemy


func _braced() -> Battler:
	var hero := Battler.new(HERO)
	hero.defend()
	return hero


func test_bat_heals_only_from_an_open_hero() -> void:
	var bat := _charging(BAT)
	bat.hp = 5
	var hit := BattleRules.heavy_strike(bat, Battler.new(HERO), rng)
	assert_true(hit.drained > 0)
	assert_eq(bat.hp, 5 + hit.drained)
	var stopped := BattleRules.heavy_strike(bat, _braced(), rng)
	assert_eq(stopped.drained, 0)
	assert_false(stopped.broke_stance, "Obrona tylko ratuje krew")


func test_any_hit_knocks_the_bat_out_of_its_dive() -> void:
	var calm_bat := BAT.duplicate() as BattlerStats
	calm_bat.luck = 0
	assert_true(BattleRules.strike(BattleSim.hero_at(LEVEL), _charging(calm_bat), null, rng).interrupted)


func test_beetle_shell_stops_fire_and_cracks_on_a_strong_blow() -> void:
	var beetle := _charging(BEETLE)
	assert_true(BattleRules.strike(Battler.newcomer(HERO), beetle, EMBER, rng).blocked)
	BattleRules.heavy_strike(beetle, _braced(), rng)
	assert_true(beetle.has_guard_up(), "Obrona tylko osłabia uderzenie")
	beetle.charge.charging = true
	var blow := BattleRules.strike(BattleSim.hero_at(LEVEL), beetle, BattleSim.CLEAVE, rng)
	assert_true(blow.interrupted and blow.broke_guard)


func test_stump_roots_an_open_hero_for_one_turn() -> void:
	var hero := Battler.new(HERO)
	assert_true(BattleRules.heavy_strike(_charging(STUMP), hero, rng).snared)
	assert_true(hero.status.has(StatusSet.Kind.SNARED))
	hero.status.end_turn()
	assert_false(hero.status.has(StatusSet.Kind.SNARED))
	assert_false(BattleRules.heavy_strike(_charging(STUMP), _braced(), rng).snared)


func test_weakness_interrupts_a_charge() -> void:
	var stump := _charging(STUMP)
	var hit := BattleRules.strike(Battler.newcomer(HERO), stump, EMBER, rng)
	assert_true(hit.interrupted)
	assert_true(stump.is_broken())
	var calm := Battler.new(STUMP)
	assert_false(BattleRules.strike(Battler.newcomer(HERO), calm, EMBER, rng).interrupted, "nic nie szykował")


func test_only_a_strong_hit_cuts_the_howl() -> void:
	var hero := BattleSim.hero_at(LEVEL)
	hero.stats = HERO.duplicate()
	hero.stats.luck = 0
	hero.stats.luck_per_level = 0.0
	var calm_wolf := WOLF.duplicate() as BattlerStats
	calm_wolf.luck = 0
	assert_false(BattleRules.strike(hero, _charging(calm_wolf), null, rng).interrupted, "zwykły atak za słaby")
	assert_true(BattleRules.strike(hero, _charging(calm_wolf), BattleSim.CLEAVE, rng).interrupted)


func test_howl_strengthens_the_standing_pack() -> void:
	var wolf := Battler.new(WOLF)
	var friend := Battler.new(BAT)
	var fallen := Battler.new(BAT)
	fallen.hp = 0
	BattleRules.rally(wolf, [wolf, friend, fallen] as Array[Battler])
	assert_true(wolf.status.dealt_multiplier() > 1.0)
	assert_true(friend.status.dealt_multiplier() > 1.0)
	assert_eq(fallen.status.dealt_multiplier(), 1.0)


func test_reading_intents_pays_off_in_the_hollow() -> void:
	for group: Array in [[BAT, BAT], [BAT, BEETLE]]:
		var lost: Array[float] = []
		for style: BattleSim.Style in [BattleSim.Style.SPAM, BattleSim.Style.READ_SKILL]:
			var sim := BattleSim.new()
			sim.rng.seed = 7
			lost.append(sim.average_lost(group, style, LEVEL, FIGHTS))
		assert_true(lost[1] <= lost[0] * 0.9, "%s: bez czytania %.1f, z czytaniem %.1f" % [group[0].display_name, lost[0], lost[1]])


func test_fire_is_the_answer_to_the_stump() -> void:
	var lost: Array[float] = []
	for skill: Skill in [BattleSim.CLEAVE, EMBER]:
		var sim := BattleSim.new()
		sim.rng.seed = 7
		sim.main_skill = skill
		lost.append(sim.average_lost([STUMP], BattleSim.Style.READ_SKILL, LEVEL, FIGHTS))
	assert_true(lost[1] < lost[0] * 0.5, "Cleave %.1f, ogień %.1f" % [lost[0], lost[1]])
