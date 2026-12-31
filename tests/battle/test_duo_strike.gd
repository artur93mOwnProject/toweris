extends TestCase
## Wspólna technika Płonący Cierń: ogień bohatera podpala Znak ciernia Asebiego.

const GUARDIAN := preload("res://data/battlers/root_guardian.tres")
const FLARE := preload("res://data/moves/guardian_flare.tres")
const MARK := preload("res://data/skills/thorn_mark.tres")
const WORDS := preload("res://data/dialogues/duo_discovery.tres")
const DUO := DuoStrike.SKILL

var rng := RandomNumberGenerator.new()
var hero: Battler
var asebi: Battler
var party: Array[Battler] = []
var foe: Battler


func before_each() -> void:
	rng.seed = 5
	hero = BattleSim.hero_at(7)
	asebi = TeamSim.ASEBI.recruit(hero)
	party = [hero, asebi]
	foe = Battler.new(GUARDIAN)


func _foes() -> Array[Battler]:
	return [foe]


func _mark() -> void:
	SkillAction.apply(asebi, MARK, _foes())


func test_needs_a_mark_and_a_free_partner_with_sp() -> void:
	assert_eq(DuoStrike.missing(DUO, party, _foes()), SkillCheck.Missing.MARK)
	_mark()
	assert_eq(DuoStrike.missing(DUO, party, _foes()), SkillCheck.Missing.NONE)
	asebi.sp = DUO.partner_sp - 1
	assert_eq(DuoStrike.missing(DUO, party, _foes()), SkillCheck.Missing.PARTNER_SP)
	asebi.status.add(StatusSet.Kind.HELD, 2, 1)
	assert_eq(DuoStrike.missing(DUO, party, _foes()), SkillCheck.Missing.PARTNER)
	assert_eq(DuoStrike.missing(DUO, [hero] as Array[Battler], _foes()), SkillCheck.Missing.PARTNER, "sam nie umie")


func test_only_marked_enemies_are_targets() -> void:
	var other := Battler.new(GUARDIAN)
	_mark()
	assert_eq(DuoStrike.targets(DUO, [other, foe] as Array[Battler]), _foes())
	assert_eq(DuoStrike.targets(null, [other, foe] as Array[Battler]).size(), 2, "zwykły cios w każdego")


func test_burns_the_mark_and_costs_both() -> void:
	_mark()
	var sp := asebi.sp
	var hit := DuoStrike.strike(hero, foe, DUO, party, rng)
	assert_true(hit.damage > 0 and not hit.dodged)
	assert_false(foe.status.has(StatusSet.Kind.MARKED))
	assert_eq(asebi.sp, sp - DUO.partner_sp)


func test_counts_as_a_hit_from_both() -> void:
	_mark()
	foe.charge.move = FLARE
	foe.charge.charging = true
	assert_true(DuoStrike.strike(hero, foe, DUO, party, rng).interrupted)


func test_flag_teaches_it_once_and_only_with_the_partner() -> void:
	var known := func(flag: String) -> bool: return flag == DuoStrike.KNOWN_FLAG
	DuoStrike.teach([hero] as Array[Battler], known)
	assert_false(hero.skills.known.has(DUO), "bez Asebiego")
	DuoStrike.teach(party, func(_flag: String) -> bool: return false)
	assert_false(hero.skills.known.has(DUO), "bez flagi")
	DuoStrike.teach(party, known)
	DuoStrike.teach(party, known)
	assert_eq(hero.skills.known.count(DUO), 1)


## Działa w walce nawet wtedy, gdy w płatku nie ma już miejsca, i nie dubluje się na liście.
func test_always_ready_for_battle() -> void:
	for petal_skill: String in ["thorn_mark", "weaken"]:
		hero.learn(load("res://data/skills/%s.tres" % petal_skill))
	hero.learn(DUO)
	assert_eq(FlowerChoices.skills(hero).count(DUO), 1)


func test_cut_in_opens_holds_and_closes_on_whole_pixels() -> void:
	assert_eq(DuoCutIn.half_height(0.0), 0)
	assert_eq(DuoCutIn.half_height(DuoCutIn.length() / 2.0), int(DuoCutIn.HALF))
	assert_eq(DuoCutIn.half_height(DuoCutIn.length()), 0)
	assert_true(DuoCutIn.slide(0.0) > 200 and DuoCutIn.slide(DuoCutIn.OPEN_TIME + DuoCutIn.SLIDE_TIME) == 0)
	assert_true(DuoCutIn.portrait_of(hero) != null and DuoCutIn.portrait_of(asebi) != null)
	assert_true(DuoCutIn.length() < 1.2, "krótko")


func test_texts_are_translated() -> void:
	for key: String in [DUO.display_name, DUO.description, "SKILL_TRAIT_PARTNER", "SKILL_NEEDS_PARTNER", "SKILL_NEEDS_PARTNER_SP", "SKILL_NEEDS_MARK"]:
		assert_translated(key)
	for line in WORDS.lines:
		assert_translated(line.text)
