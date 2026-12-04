extends TestCase
## Testy umiejętności: SP postaci, warunki użycia (SP, rodzaj broni), obrażenia i komendy w menu walki.

const CLEAVE := preload("res://data/skills/cleave.tres")
const AXE := preload("res://data/items/axe.tres")
const HERO := preload("res://data/battlers/hero.tres")

var stats: BattlerStats
var hero: Battler
var inventory: Inventory


func before_each() -> void:
	stats = BattlerStats.new()
	stats.max_hp = 30
	stats.attack_min = 5
	stats.attack_max = 5
	stats.max_sp = 10
	stats.sp_per_level = 2
	hero = Battler.new(stats)
	inventory = Inventory.new()


func _equip_axe() -> void:
	inventory.add(AXE)
	hero.equipment.equip(AXE, inventory)


func test_starts_with_full_sp_and_grows_with_level() -> void:
	assert_eq(hero.sp, 10)
	hero.gain_xp(Battler.xp_for_level(2))
	assert_eq(hero.max_sp(), 12)
	assert_eq(hero.sp, 12, "awans odnawia SP")


func test_heal_full_restores_sp() -> void:
	hero.sp = 1
	hero.heal_full()
	assert_eq(hero.sp, 10)


func test_learn_adds_skill_once() -> void:
	hero.learn(CLEAVE)
	hero.learn(CLEAVE)
	assert_eq(hero.skills.size(), 1)


func test_cleave_needs_blade_weapon() -> void:
	assert_eq(hero.missing_for(CLEAVE), SkillCheck.Missing.WEAPON, "bez broni")
	_equip_axe()
	assert_eq(hero.missing_for(CLEAVE), SkillCheck.Missing.NONE, "z siekierą")
	assert_true(hero.can_use(CLEAVE))


func test_not_enough_sp() -> void:
	_equip_axe()
	hero.sp = CLEAVE.sp_cost - 1
	assert_eq(hero.missing_for(CLEAVE), SkillCheck.Missing.SP)
	assert_false(hero.can_use(CLEAVE))


func test_spend_sp() -> void:
	hero.spend_sp(CLEAVE)
	assert_eq(hero.sp, 10 - CLEAVE.sp_cost)
	hero.sp = 1
	hero.spend_sp(CLEAVE)
	assert_eq(hero.sp, 0, "nie schodzi poniżej zera")


func test_skill_multiplies_damage() -> void:
	var rng := RandomNumberGenerator.new()
	assert_eq(hero.roll_damage(null, rng), 5, "zwykły atak")
	assert_eq(hero.roll_damage(CLEAVE, rng), 10, "cięcie x2")


func test_skill_command_only_when_hero_knows_skills() -> void:
	assert_eq(BattleCommandMenu.commands_for(hero, false), ["CMD_ATTACK"] as Array[String])
	hero.learn(CLEAVE)
	assert_eq(BattleCommandMenu.commands_for(hero, false), ["CMD_ATTACK", "CMD_SKILL"] as Array[String])


func test_equip_command_when_battle_has_inventory() -> void:
	assert_eq(BattleCommandMenu.commands_for(hero, true), ["CMD_ATTACK", "CMD_EQUIP"] as Array[String])
	hero.learn(CLEAVE)
	assert_eq(BattleCommandMenu.commands_for(hero, true), ["CMD_ATTACK", "CMD_SKILL", "CMD_EQUIP"] as Array[String],
			"Skill zostaje na drugim miejscu")


func test_skill_data_is_complete() -> void:
	assert_true(CLEAVE.sp_cost > 0)
	assert_true(CLEAVE.power > 1.0)
	assert_eq(CLEAVE.required_weapon, Item.WeaponKind.BLADE)
	assert_eq(AXE.weapon_kind, Item.WeaponKind.BLADE, "siekiera to broń sieczna")
	assert_true(HERO.max_sp >= CLEAVE.sp_cost, "bohater ma SP na cięcie")
	for key in ["CMD_SKILL", "CMD_EQUIP", "BATTLE_EQUIPS", "SKILL_COST", "SKILL_NOT_ENOUGH_SP", "SKILL_NEEDS_BLADE", "BATTLE_USES_SKILL",
			CLEAVE.display_name, CLEAVE.description]:
		assert_translated(key)
