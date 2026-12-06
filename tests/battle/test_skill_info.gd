extends TestCase
## Testy karty umiejętności: zakres obrażeń zgodny z losowaniem w walce i cechy umiejętności.

const CLEAVE := preload("res://data/skills/cleave.tres")
const AXE := preload("res://data/items/axe.tres")

var hero: Battler


func before_each() -> void:
	var stats := BattlerStats.new()
	stats.max_hp = 30
	stats.attack_min = 4
	stats.attack_max = 7
	hero = Battler.new(stats)


func _skill(power: float) -> Skill:
	var skill := Skill.new()
	skill.power = power
	return skill


func test_range_is_attack_times_power() -> void:
	assert_eq(SkillInfo.damage_range(hero, _skill(1.0)), Vector2i(4, 7))
	assert_eq(SkillInfo.damage_range(hero, _skill(1.5)), Vector2i(6, 11), "7 × 1.5 = 10.5 → 11")


func test_range_includes_equipped_weapon() -> void:
	var inventory := Inventory.new()
	inventory.add(AXE)
	hero.equipment.equip(AXE, inventory)
	var bonus := AXE.attack_bonus
	assert_eq(SkillInfo.damage_range(hero, _skill(1.0)), Vector2i(4 + bonus, 7 + bonus))


func test_rolls_stay_inside_range() -> void:
	var skill := _skill(1.5)
	var span := SkillInfo.damage_range(hero, skill)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen := Vector2i(999, -1)
	for i in 200:
		var damage := hero.roll_damage(skill, rng)
		seen = Vector2i(mini(seen.x, damage), maxi(seen.y, damage))
	assert_eq(seen, span, "karta pokazuje dokładnie to, co może wypaść")


func test_power_zero_deals_no_damage() -> void:
	assert_false(SkillInfo.deals_damage(_skill(0.0)))
	assert_true(SkillInfo.deals_damage(_skill(1.0)))


func test_traits_of_cleave() -> void:
	var traits := SkillInfo.traits(CLEAVE)
	assert_eq(traits.size(), 2)
	assert_eq(traits[0], SkillInfo.TRAIT_BREAKS_GUARD)
	assert_eq(traits[1], "SKILL_TRAIT_NEEDS_BLADE")
	assert_eq(SkillInfo.traits(_skill(1.0)).size(), 0, "zwykła umiejętność bez cech")


func test_element_is_the_first_trait() -> void:
	var skill := _skill(1.0)
	skill.element = Element.Kind.FIRE
	skill.breaks_guard = true
	var traits := SkillInfo.traits(skill)
	assert_eq(traits[0], "ELEMENT_FIRE")
	assert_eq(traits[1], SkillInfo.TRAIT_BREAKS_GUARD)
