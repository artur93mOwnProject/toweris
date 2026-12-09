extends TestCase
## Testy treści karty postaci (HeroSheet): kolejność i wartości wierszy, paski HP/SP.


func _hero() -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = 20
	stats.max_sp = 6
	stats.damage_min = 2
	stats.damage_max = 4
	stats.attack = 1
	stats.defense = 2
	stats.magic_defense = 1
	stats.power = 3
	stats.speed = 5
	stats.luck = 7
	return Battler.new(stats)


func _values(rows: Array[HeroSheet.Row]) -> Array[String]:
	var values: Array[String] = []
	for row in rows:
		values.append(row.value)
	return values


func test_base_rows_are_growing_stats() -> void:
	var rows := HeroSheet.base_rows(_hero())
	assert_eq(rows.size(), HeroSheet.ROWS_PER_COLUMN)
	assert_eq(rows[0].key, "STAT_ATTACK")
	assert_eq(_values(rows), ["1", "2", "1", "3", "5", "7"] as Array[String])


func test_detail_rows_follow_damage_rules() -> void:
	var rows := HeroSheet.detail_rows(_hero())
	assert_eq(rows.size(), HeroSheet.ROWS_PER_COLUMN)
	assert_eq(rows[0].key, "STAT_DAMAGE")
	# Obrona 2: 10/12 obrażeń, czyli -16.7%; Moc 3: +15%; Szczęście 7: krytyk 7%, unik 3.5%
	assert_eq(_values(rows), ["3-5", "16.7%", "9.1%", "+15%", "7%", "3.5%"] as Array[String])


func test_chances_are_capped() -> void:
	var hero := _hero()
	hero.stats.luck = 80
	var rows := HeroSheet.detail_rows(hero)
	assert_eq(rows[4].value, "25%")
	assert_eq(rows[5].value, "25%")


func test_vital_rows_show_current_of_max_with_bar() -> void:
	var hero := _hero()
	hero.hp = 5
	var rows := HeroSheet.vital_rows(hero)
	assert_eq(rows[0].key, "STAT_HP")
	assert_eq(rows[0].value, "5/20")
	assert_eq(rows[0].part, 0.25)
	assert_eq(rows[1].value, "6/6")
	assert_eq(rows[1].part, 1.0)


func test_no_sp_gives_empty_bar() -> void:
	var stats := BattlerStats.new()
	var rows := HeroSheet.vital_rows(Battler.new(stats))
	assert_eq(rows[1].value, "0/0")
	assert_eq(rows[1].part, 0.0)
