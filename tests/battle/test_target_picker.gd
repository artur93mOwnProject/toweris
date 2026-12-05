extends TestCase
## Testy wyboru celu: start na pierwszym stojącym, kursor w kółko, przeskok nad pokonanymi.


func _battler(hp := 5) -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = hp
	return Battler.new(stats)


func _down() -> Battler:
	var b := _battler()
	b.take_damage(99)
	return b


func test_starts_on_first_standing() -> void:
	var a := _down()
	var b := _battler()
	var picker := TargetPicker.new([a, b] as Array[Battler])
	assert_eq(picker.current(), b)


func test_cursor_wraps_both_ways() -> void:
	var a := _battler()
	var b := _battler()
	var c := _battler()
	var picker := TargetPicker.new([a, b, c] as Array[Battler])
	picker.move(-1)
	assert_eq(picker.current(), c, "z pierwszego wstecz na ostatni")
	picker.move(1)
	assert_eq(picker.current(), a, "z ostatniego dalej na pierwszy")
	picker.move(1)
	assert_eq(picker.current(), b)


func test_skips_fallen() -> void:
	var a := _battler()
	var b := _down()
	var c := _battler()
	var picker := TargetPicker.new([a, b, c] as Array[Battler])
	picker.move(1)
	assert_eq(picker.current(), c)
	picker.move(-1)
	assert_eq(picker.current(), a)


func test_choice_only_with_two_standing() -> void:
	assert_true(TargetPicker.new([_battler(), _battler()] as Array[Battler]).needs_choice())
	var lone := TargetPicker.new([_down(), _battler()] as Array[Battler])
	assert_false(lone.needs_choice())
	lone.move(1)
	assert_true(lone.current().is_alive(), "jedyny stojący zostaje wskazany")


func test_nobody_standing() -> void:
	var picker := TargetPicker.new([_down()] as Array[Battler])
	assert_eq(picker.current(), null)
	assert_false(picker.needs_choice())
	picker.move(1)
	assert_eq(picker.current(), null)
