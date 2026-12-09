extends TestCase
## Testy Battlera: HP, obrażenia, PD i awanse.

var stats: BattlerStats


func before_each() -> void:
	stats = BattlerStats.new()
	stats.display_name = "NAME_HERO"
	stats.max_hp = 30
	stats.damage_min = 4
	stats.damage_max = 6
	stats.hp_per_level = 6
	stats.attack_per_level = 1


func test_starts_with_full_hp_at_level_one() -> void:
	var b := Battler.new(stats)
	assert_eq(b.level, 1)
	assert_eq(b.hp, 30)
	assert_true(b.is_alive())


func test_xp_for_level_follows_curve() -> void:
	assert_eq(Battler.xp_for_level(1), 0)
	assert_eq(Battler.xp_for_level(2), 10)
	assert_eq(Battler.xp_for_level(3), 30)
	assert_eq(Battler.xp_for_level(5), 100)


func test_take_damage_never_goes_below_zero() -> void:
	var b := Battler.new(stats)
	b.take_damage(100)
	assert_eq(b.hp, 0)
	assert_false(b.is_alive())


func test_gain_xp_below_threshold_keeps_level() -> void:
	var b := Battler.new(stats)
	assert_eq(b.gain_xp(9), 0)
	assert_eq(b.level, 1)
	assert_eq(b.xp_to_next_level(), 1)


func test_gain_xp_can_level_up_twice() -> void:
	var b := Battler.new(stats)
	assert_eq(b.gain_xp(30), 2)
	assert_eq(b.level, 3)


func test_level_up_raises_stats_and_heals() -> void:
	var b := Battler.new(stats)
	b.take_damage(20)
	b.gain_xp(10)
	assert_eq(b.max_hp(), 36)
	assert_eq(b.hp, 36, "awans leczy do pełna")
	assert_eq(b.damage_min(), 5)
	assert_eq(b.damage_max(), 7)


func test_roll_attack_stays_in_range() -> void:
	var b := Battler.new(stats)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 50:
		var dmg := b.roll_attack(rng)
		assert_true(dmg >= 4 and dmg <= 6, "atak %d poza zakresem 4–6" % dmg)


func test_display_name_is_translated() -> void:
	var b := Battler.new(stats)
	assert_eq(b.display_name(), "Hero")


func test_defending_halves_damage_rounding_up() -> void:
	var b := Battler.new(stats)
	b.defend()
	assert_eq(b.take_damage(5), 3)
	assert_eq(b.hp, b.max_hp() - 3)
	b.defending = false
	assert_eq(b.take_damage(5), 5, "po obronie znowu pełne obrażenia")


func test_defend_regains_a_little_sp_up_to_max() -> void:
	stats.max_sp = 5
	var b := Battler.new(stats)
	b.sp = 0
	b.defend()
	assert_eq(b.sp, Battler.DEFEND_SP)
	b.sp = b.max_sp()
	b.defend()
	assert_eq(b.sp, b.max_sp())


func test_damage_is_range_plus_attack() -> void:
	stats.attack = 3
	stats.damage_min = 1
	stats.damage_max = 3
	var b := Battler.new(stats)
	assert_eq(b.attack(), 3)
	assert_eq(Vector2i(b.damage_min(), b.damage_max()), Vector2i(4, 6))
	b.gain_xp(10)
	assert_eq(b.attack(), 4, "Atak rośnie z poziomem")
	assert_eq(b.damage_max(), 7)
