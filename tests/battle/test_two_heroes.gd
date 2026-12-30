extends TestCase
## Walka we dwóch: Asebi osłabia, bohater bije mocno, a potwór z góry mówi, w kogo celuje.

const HERO := preload("res://data/battlers/hero.tres")
const ASEBI := preload("res://data/companions/asebi.tres")
const BOAR := preload("res://data/battlers/boar.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")
const NUMBING := preload("res://data/skills/numbing_needles.tres")
const MARK := preload("res://data/skills/thorn_mark.tres")
const AXE := preload("res://data/items/axe.tres")
const SAMPLES := 200

var rng := RandomNumberGenerator.new()
var party: Array[Battler] = []


func before_each() -> void:
	rng.seed = 5
	var hero := BattleSim.hero_at(5)
	party = [hero, ASEBI.recruit(hero)]


func test_asebi_is_faster_but_hits_softer() -> void:
	for xp: int in [0, 100, 450]:
		var hero := Battler.newcomer(HERO)
		hero.gain_xp(xp)
		var asebi := ASEBI.recruit(hero)
		assert_true(asebi.speed() > hero.speed(), "szybszy na poziomie %d" % hero.level)
		assert_true(asebi.damage_max() < BattleSim.hero_at(hero.level).damage_max(), "słabszy cios")
		assert_true(asebi.max_hp() < hero.max_hp(), "mniej HP")


func test_numbing_needles_hurt_and_weaken() -> void:
	var landed := 0
	for i in SAMPLES:
		var boar := Battler.new(BOAR)
		var hit := BattleRules.strike(party[1], boar, NUMBING, rng)
		assert_eq(hit.status_landed, not hit.dodged and boar.is_alive(), "efekt tylko po trafieniu")
		assert_eq(boar.status.has(StatusSet.Kind.WEAKENED), hit.status_landed)
		landed += int(hit.status_landed and hit.damage > 0)
	assert_true(landed > SAMPLES * 0.9)


func test_thorn_mark_makes_the_strong_blow_stronger() -> void:
	assert_true(_average_cleave(true) > _average_cleave(false) * 1.2, "znak wzmacnia cięcie bohatera")


func _average_cleave(marked: bool) -> float:
	rng.seed = 5
	var total := 0
	for i in SAMPLES:
		var boar := Battler.new(BOAR)
		boar.hp = 9999
		if marked:
			SkillAction.apply(party[1], MARK, [boar])
		total += BattleRules.strike(party[0], boar, CLEAVE, rng).damage
	return float(total) / SAMPLES


func test_heavy_blow_lands_on_the_announced_hero() -> void:
	for i in 20:
		var boar := Battler.new(BOAR)
		boar.charge.charging = true
		var aimed := BattleRules.aim(boar, party, rng)
		assert_eq(BattleRules.threatened(party, [boar]), [aimed] as Array[Battler])
		assert_eq(BattleRules.heavy_target(boar, party, rng), aimed)


func test_blow_moves_to_the_other_when_the_aimed_one_falls() -> void:
	var boar := Battler.new(BOAR)
	boar.charge.charging = true
	var aimed := BattleRules.aim(boar, party, rng)
	aimed.hp = 0
	var other := party[0] if aimed == party[1] else party[1]
	assert_eq(BattleRules.heavy_target(boar, party, rng), other)


func test_lone_hero_gets_no_aim_sign() -> void:
	var boar := Battler.new(BOAR)
	boar.charge.charging = true
	var alone: Array[Battler] = [party[0]]
	BattleRules.aim(boar, alone, rng)
	assert_true(BattleRules.threatened(alone, [boar]).is_empty())


func test_broken_enemy_aims_at_nobody() -> void:
	var boar := Battler.new(BOAR)
	boar.charge.charging = true
	BattleRules.aim(boar, party, rng)
	boar.break_stance(party[0])
	assert_true(BattleRules.threatened(party, [boar]).is_empty())


func test_fallen_get_up_with_one_hp() -> void:
	party[1].hp = 0
	var hp := party[0].hp
	BattleRules.raise_fallen(party)
	assert_eq([party[0].hp, party[1].hp], [hp, 1])


func test_each_hero_wears_only_their_kind_of_weapon() -> void:
	var bag := Inventory.new()
	for item in [AXE, SaveAssets.item("needles"), SaveAssets.item("leather_cap")]:
		bag.add(item)
	assert_false(party[0].gear_choices(Item.Slot.WEAPON, bag).has(SaveAssets.item("needles")), "bohater nie rzuca igłami")
	assert_false(party[1].gear_choices(Item.Slot.WEAPON, bag).has(AXE), "Asebi nie bierze siekiery")
	assert_true(party[0].can_wear(AXE))
	assert_true(party[1].can_wear(SaveAssets.item("leather_cap")), "reszta pasuje każdemu")


func test_party_member_without_a_map_figure_has_a_fighter() -> void:
	var figure := ASEBI.stats.fighter.instantiate()
	assert_true(figure is Fighter, "postać na czas walki")
	assert_false(figure is GuestFighter, "bez smug sojusznika")
	figure.free()


func test_no_crux_fill_without_a_crux_skill() -> void:
	party[1].crux.on_dealt(9999, 10)
	assert_eq(party[1].crux_fill(), 0.0)


func test_new_texts_are_translated() -> void:
	for key: String in ["NAME_ASEBI", "ITEM_NEEDLES", "ITEM_NEEDLES_DESC", "SKILL_NUMBING_NEEDLES", "SKILL_NUMBING_NEEDLES_DESC",
			"TREE_HINT_PARTY", "BATTLE_AIMS_AT"]:
		assert_translated(key)
