extends TestCase
## Asebi gra się inaczej niż bohater: sam bije słabo, ale jego osłabienia połączone z ciosami bohatera opłacają się
## bardziej niż bicie we dwóch.

const HERO := preload("res://data/battlers/hero.tres")
const ASEBI := preload("res://data/companions/asebi.tres")
const HAMMER := preload("res://data/battlers/candidate_hammer.tres")
const ARCHER := preload("res://data/battlers/candidate_archer.tres")
const BEETLE := preload("res://data/battlers/beetle.tres")
const STUMP := preload("res://data/battlers/stump.tres")
const WOLF := preload("res://data/battlers/wolf.tres")
const LEVEL := 6
const FIGHTS := 200


func _average(monsters: Array, style: DuoSim.Style) -> Dictionary:
	var sim := DuoSim.new()
	sim.rng.seed = 5
	return sim.average(monsters, style, LEVEL, FIGHTS)


func test_weakening_a_strong_enemy_beats_plain_hitting() -> void:
	for stats: BattlerStats in [HAMMER, ARCHER]:
		var bash := _average([stats], DuoSim.Style.BASH)
		var combo := _average([stats], DuoSim.Style.COMBO)
		assert_true(combo.lost <= bash.lost * 0.75, "%s: straty %.1f zamiast %.1f" % [stats.display_name, combo.lost, bash.lost])
		assert_true(combo.rounds < bash.rounds, "%s: szybciej" % stats.display_name)


func test_each_weakness_pays_alone_and_together_best() -> void:
	var bash := _average([HAMMER], DuoSim.Style.BASH)
	var combo := _average([HAMMER], DuoSim.Style.COMBO)
	for style: DuoSim.Style in [DuoSim.Style.MARK, DuoSim.Style.NUMB]:
		var alone := _average([HAMMER], style)
		assert_true(alone.lost < bash.lost, "styl %d lepszy niż bicie" % style)
		assert_true(combo.lost < alone.lost, "razem lepiej niż styl %d" % style)


func test_weakening_helps_against_packs_too() -> void:
	for group: Array in [[BEETLE, BEETLE], [STUMP, WOLF]]:
		assert_true(_average(group, DuoSim.Style.COMBO).lost < _average(group, DuoSim.Style.BASH).lost)


func test_asebi_cannot_replace_the_hero() -> void:
	var hero := BattleSim.hero_at(LEVEL)
	var asebi := ASEBI.recruit(hero)
	assert_true(asebi.damage_max() <= hero.damage_min() * 0.75, "o ćwierć słabszy cios")
	for skill in asebi.skills.known:
		assert_true(SkillInfo.damage_range(asebi, skill).y < HAMMER.heavy.breaks_on_damage * HAMMER.max_hp,
				"mocny cios ma tylko bohater: %s" % skill.display_name)
		assert_eq(skill.petal, Petal.Kind.THORN)


func test_asebi_acts_first_so_the_hero_uses_the_mark_at_once() -> void:
	var hero := BattleSim.hero_at(LEVEL)
	var party: Array[Battler] = [hero, ASEBI.recruit(hero)]
	var foes: Array[Battler] = [Battler.new(HAMMER), Battler.new(BEETLE), Battler.new(STUMP), Battler.new(WOLF), Battler.new(ARCHER)]
	assert_eq(TurnOrder.round(party, foes)[0], party[1])
