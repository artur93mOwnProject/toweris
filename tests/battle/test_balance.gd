extends TestCase
## Balans na prawdziwych regułach (BattleSim): kto ignoruje zamiary, z królem zwykle przegrywa, kto się
## przed mocnym ciosem broni, wygrywa. Ziarno stałe, więc wynik jest powtarzalny.
## Pełna tabela do strojenia liczb: tools/sim_battle.gd.

const KING := preload("res://data/battlers/king_slime.tres")
const SLIME := preload("res://data/battlers/slime.tres")
const BOAR := preload("res://data/battlers/boar.tres")
const MUSHROOM := preload("res://data/battlers/mushroom.tres")
const TWIN_CUT := preload("res://data/skills/twin_cut.tres")
const FIGHTS := 1000
const STORY_LEVEL := 2  ## poziom po trzech strażnikach, czyli przy pierwszym spotkaniu z królem
const TRAINED_LEVEL := 3  ## gracz, który przed królem dorobił PD na krążących slime'ach

var sim := BattleSim.new()


func before_each() -> void:
	sim = BattleSim.new()
	sim.rng.seed = 7


func test_king_punishes_ignoring_intents() -> void:
	for knows_cleave: bool in [true, false]:  # w grze cięcia uczy dopiero król
		var rate := sim.win_rate([KING], BattleSim.Style.ATTACK, STORY_LEVEL, FIGHTS, knows_cleave)
		assert_true(rate <= 0.3, "klikanie wygrywa %d%%" % roundi(rate * 100))


func test_king_punishes_cleave_spam() -> void:
	var rate := sim.win_rate([KING], BattleSim.Style.SPAM, STORY_LEVEL, FIGHTS, false)
	assert_true(rate <= 0.3, "spam Cleave wygrywa %d%%" % roundi(rate * 100))


func test_king_punishes_ember_spam() -> void:
	sim.main_skill = BattleSim.EMBER
	for level: int in [STORY_LEVEL, TRAINED_LEVEL]:
		var rate := sim.win_rate([KING], BattleSim.Style.SPAM, level, FIGHTS, false)
		assert_true(rate <= (0.3 if level == STORY_LEVEL else 0.5), "poziom %d: spam ognia wygrywa %d%%" % [level, roundi(rate * 100)])


func test_ember_is_a_choice_not_always_better() -> void:
	for case: Array in [[MUSHROOM, true], [SLIME, false]]:
		sim.main_skill = BattleSim.CLEAVE
		sim.rng.seed = 7
		var plain := sim.average_lost([case[0]], BattleSim.Style.ATTACK, STORY_LEVEL, FIGHTS)
		sim.main_skill = BattleSim.EMBER
		sim.rng.seed = 7
		var fire := sim.average_lost([case[0]], BattleSim.Style.SPAM, STORY_LEVEL, FIGHTS)
		assert_eq(fire < plain, case[1], "%s: atak %.1f, ogień %.1f" % [case[0].display_name, plain, fire])


func test_king_still_threatens_a_trained_hero() -> void:
	for style: BattleSim.Style in [BattleSim.Style.ATTACK, BattleSim.Style.SPAM]:
		var rate := sim.win_rate([KING], style, TRAINED_LEVEL, FIGHTS, false)
		assert_true(rate <= 0.5, "bez czytania wygrywa %d%%" % roundi(rate * 100))


func test_king_is_beatable_by_reading_intents() -> void:
	for knows_cleave: bool in [true, false]:
		var rate := sim.win_rate([KING], BattleSim.Style.READ, STORY_LEVEL, FIGHTS, knows_cleave)
		assert_true(rate >= 0.9, "czytanie wygrywa %d%%" % roundi(rate * 100))


func test_single_random_fights_are_not_deadly_at_full_hp() -> void:
	for stats: BattlerStats in [SLIME, MUSHROOM, BOAR]:
		assert_true(sim.win_rate([stats], BattleSim.Style.ATTACK, STORY_LEVEL, FIGHTS) >= 0.99, stats.display_name)


func test_reading_intents_saves_hp_in_common_fights() -> void:
	for group: Array in [[SLIME], [SLIME, SLIME], [BOAR]]:  # grzybka się nie przeczekuje, tylko dobija
		_assert_saves_hp(group, BattleSim.Style.ATTACK, BattleSim.Style.READ, STORY_LEVEL)


func test_reading_intents_beats_skill_spam_against_the_boar() -> void:
	for skill: Skill in [BattleSim.CLEAVE, TWIN_CUT, BattleSim.EMBER]:
		sim.main_skill = skill
		for level: int in [STORY_LEVEL, TRAINED_LEVEL]:
			_assert_saves_hp([BOAR], BattleSim.Style.SPAM, BattleSim.Style.READ_SKILL, level)


## Styl `reads` ma kosztować co najmniej 15% HP mniej niż `ignores`.
func _assert_saves_hp(group: Array, ignores: BattleSim.Style, reads: BattleSim.Style, level: int) -> void:
	sim.rng.seed = 7
	var careless := sim.average_lost(group, ignores, level, FIGHTS)
	sim.rng.seed = 7
	var careful := sim.average_lost(group, reads, level, FIGHTS)
	assert_true(careful <= careless * 0.85, "%s x%d, poziom %d: bez czytania %.1f, z czytaniem %.1f" % [
			group[0].display_name, group.size(), level, careless, careful])
