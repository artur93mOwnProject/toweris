extends TestCase
## Ogień poza ciosem: tarcza parzy atakującego, żar tli się także pod pancerzem.

const HERO := preload("res://data/battlers/hero.tres")
const BEETLE := preload("res://data/battlers/beetle.tres")
const STUMP := preload("res://data/battlers/stump.tres")
const WOLF := preload("res://data/battlers/wolf.tres")
const SHIELD := preload("res://data/skills/flame_shield.tres")
const SMOULDER := preload("res://data/skills/smoulder.tres")

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 4


func _shielded() -> Battler:
	var hero := Battler.newcomer(HERO)
	SkillAction.apply(hero, SHIELD, [hero] as Array[Battler])
	return hero


func test_flame_shield_burns_the_attacker() -> void:
	var wolf := Battler.new(WOLF)
	var hit := BattleRules.heavy_strike(wolf, _shielded(), rng)
	assert_true(hit.scorched > 0)
	assert_eq(wolf.hp, wolf.max_hp() - hit.scorched)
	assert_eq(BattleRules.heavy_strike(Battler.new(WOLF), Battler.new(HERO), rng).scorched, 0)


func test_flame_shield_can_finish_the_attacker() -> void:
	var stump := Battler.new(STUMP)
	stump.hp = 1
	BattleRules.heavy_strike(stump, _shielded(), rng)
	assert_false(stump.is_alive())


func test_smoulder_creeps_under_armour_for_three_turns() -> void:
	var beetle := Battler.new(BEETLE)
	SkillAction.apply(Battler.newcomer(HERO), SMOULDER, [beetle] as Array[Battler])
	assert_true(beetle.has_guard_up())
	var burned := 0
	for i in 5:
		burned += int(FireRules.burn_tick(beetle) > 0)
		beetle.status.end_turn()
	assert_eq(burned, 3)


func test_weakness_makes_the_fire_stronger() -> void:
	var hero := Battler.newcomer(HERO)
	assert_true(FireRules.damage(hero, Battler.new(STUMP), 2.0) > FireRules.damage(hero, Battler.new(WOLF), 2.0))


func test_new_fire_skills_need_the_fire_bloom() -> void:
	var other := HERO.duplicate() as BattlerStats
	other.bloom_elements = [Element.Kind.WATER] as Array[Element.Kind]
	for skill: Skill in [SHIELD, SMOULDER]:
		assert_true(Battler.newcomer(HERO).suits_bloom(skill))
		assert_false(Battler.new(other).suits_bloom(skill))
		assert_translated(skill.display_name, skill.display_name)


func test_shield_dies_with_its_owner() -> void:
	var hero := _shielded()
	hero.hp = 1
	var stump := Battler.new(STUMP)
	stump.hp = 1
	assert_eq(BattleRules.heavy_strike(stump, hero, rng).scorched, 0)
	assert_true(stump.is_alive())


func test_both_sides_down_is_a_defeat() -> void:
	var hero := Battler.newcomer(HERO)
	var wolf := Battler.new(WOLF)
	SkillAction.apply(hero, SMOULDER, [wolf] as Array[Battler])
	wolf.hp = 1
	hero.hp = 0
	FireRules.burn_tick(wolf)
	assert_false(wolf.is_alive())
	assert_eq(BattleRules.outcome([hero] as Array[Battler], [wolf] as Array[Battler]), BattleRules.Outcome.LOST)
