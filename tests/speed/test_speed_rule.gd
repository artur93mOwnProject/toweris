extends TestCase
## Testy tempa gry: co przyspieszamy, jak przełącza się tempo i co zawsze leci normalnie.

const Context := SpeedRule.Context


func test_battle_cycles_through_three_speeds() -> void:
	var rule := SpeedRule.new()
	var seen: Array[int] = []
	for i in 4:
		seen.append(rule.speed(Context.BATTLE))
		rule.cycle(Context.BATTLE)
	assert_eq(seen, [1, 2, 3, 1] as Array[int])


func test_travel_has_two_speeds_and_own_setting() -> void:
	var rule := SpeedRule.new()
	rule.cycle(Context.TRAVEL)
	assert_eq(rule.speed(Context.TRAVEL), 2)
	assert_eq(rule.speed(Context.BATTLE), 1, "walka ma osobne tempo")
	rule.cycle(Context.TRAVEL)
	assert_eq(rule.speed(Context.TRAVEL), 1)


func test_normal_context_never_speeds_up() -> void:
	var rule := SpeedRule.new()
	rule.cycle(Context.NORMAL)
	assert_eq(rule.speed(Context.NORMAL), 1)
	assert_false(SpeedRule.can_change(Context.NORMAL))


func test_dialogue_and_map_change_win_over_battle() -> void:
	assert_eq(SpeedRule.context_of(true, false, true, true, true), Context.NORMAL, "dialog w walce")
	assert_eq(SpeedRule.context_of(false, true, false, false, true), Context.NORMAL, "zmiana mapy")


func test_held_buttons_use_real_time() -> void:
	Engine.time_scale = 3.0
	assert_almost(SpeedRule.real_delta(0.3), 0.1)
	Engine.time_scale = 1.0


func test_battle_pauses_world_but_menu_is_normal() -> void:
	assert_eq(SpeedRule.context_of(false, false, true, true, true), Context.BATTLE)
	assert_eq(SpeedRule.context_of(false, false, false, true, true), Context.NORMAL, "menu na mapie świata")
	assert_eq(SpeedRule.context_of(false, false, false, false, true), Context.TRAVEL)
	assert_eq(SpeedRule.context_of(false, false, false, false, false), Context.NORMAL, "zwykła mapa")
