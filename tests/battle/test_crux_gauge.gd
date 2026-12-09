extends TestCase
## Testy paska Crux: rośnie od ciosów zadanych i otrzymanych, nie przekracza pełnego, cios Crux go zeruje.


func test_taken_damage_fills_by_share_of_own_hp() -> void:
	var gauge := CruxGauge.new()
	gauge.on_taken(15, 30)
	assert_eq(gauge.value, 50, "połowa HP = pół paska")
	gauge.on_taken(30, 30)
	assert_eq(gauge.value, CruxGauge.FULL, "nie więcej niż pełny")
	assert_true(gauge.is_full())


func test_dealt_damage_fills_slower() -> void:
	var gauge := CruxGauge.new()
	gauge.on_dealt(12, 12)
	assert_eq(gauge.value, 50, "cały slime = pół paska")
	gauge.on_dealt(1, 1000)
	assert_eq(gauge.value, 51, "każde trafienie coś daje")


func test_zero_damage_gives_nothing_and_spend_empties() -> void:
	var gauge := CruxGauge.new()
	gauge.on_taken(0, 30)
	assert_eq(gauge.value, 0)
	gauge.on_taken(30, 30)
	gauge.spend()
	assert_eq(gauge.value, 0)
	assert_almost(gauge.fill(), 0.0)


func test_strike_charges_both_sides() -> void:
	var stats := BattlerStats.new()
	stats.max_hp = 20
	stats.damage_min = 10
	stats.damage_max = 10
	var a := Battler.new(stats)
	var b := Battler.new(stats)
	BattleRules.strike(a, b, null, RandomNumberGenerator.new())
	assert_eq(a.crux.value, 25, "zadał pół HP celu")
	assert_eq(b.crux.value, 50, "stracił pół swojego HP")
