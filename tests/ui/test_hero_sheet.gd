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


func test_combat_rows_in_card_order() -> void:
	var rows := HeroSheet.combat_rows(_hero())
	var keys: Array[String] = []
	var values: Array[String] = []
	for row in rows:
		keys.append(row.key)
		values.append(row.value)
	assert_eq(keys, ["STAT_ATTACK", "STAT_DAMAGE", "STAT_DEFENSE", "STAT_MAGIC_DEFENSE", "STAT_POWER", "STAT_SPEED", "STAT_LUCK"] as Array[String])
	assert_eq(values, ["1", "3-5", "2", "1", "3", "5", "7"] as Array[String])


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
