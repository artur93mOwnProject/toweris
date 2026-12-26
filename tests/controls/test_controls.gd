extends TestCase
## Pad: każda akcja ma klawisz i przycisk, gałka daje jeden krok na wychylenie, podpowiedzi znają swoje znaczniki.

const TABLE := "res://locale/translations.csv"


func test_every_action_works_on_keyboard_and_pad() -> void:
	var actions := InputMap.get_actions().filter(func(a: StringName) -> bool:
			return not a.begins_with("ui_") or a in [&"ui_accept", &"ui_cancel"])
	assert_true(actions.size() >= 18, "akcji: %d" % actions.size())
	for action: StringName in actions:
		var events := InputMap.action_get_events(action)
		assert_true(events.any(func(e: InputEvent) -> bool: return e is InputEventKey), "%s: klawisz" % action)
		assert_true(events.any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton or e is InputEventJoypadMotion), "%s: pad" % action)


func test_one_tilt_is_one_step() -> void:
	var stick := Stick.new()
	var steps := 0
	for tilt: float in [0.1, 0.3, 0.6, 0.8, 1.0, 0.9, 0.5, 0.4]:
		steps += int(stick.update(Vector2(tilt, 0.05)))
	assert_eq(steps, 1)
	assert_eq(stick.direction, Vector2i.RIGHT)
	assert_true(stick.update(Vector2(0.2, 0.0)))
	assert_eq(stick.direction, Vector2i.ZERO)


func test_stick_keeps_the_direction_on_a_diagonal() -> void:
	var stick := Stick.new()
	stick.update(Vector2(0.0, -1.0))
	assert_eq(stick.direction, Vector2i.UP)
	assert_false(stick.update(Vector2(0.72, -0.7)), "na ukos nie drga")
	assert_true(stick.update(Vector2(0.95, -0.4)))
	assert_eq(stick.direction, Vector2i.RIGHT)
	assert_true(stick.update(Vector2(-1.0, 0.0)), "od razu w drugą stronę")
	assert_eq(stick.direction, Vector2i.LEFT)


func test_hints_follow_the_device() -> void:
	ControlNames.pad = false
	assert_eq(ControlNames.fill("{accept}: ok %d"), "Enter: ok %d")
	ControlNames.pad = true
	assert_eq(ControlNames.fill("{accept}: ok %d"), "A: ok %d")
	ControlNames.pad = false


func test_every_mark_in_the_texts_is_known() -> void:
	assert_eq(ControlNames.PAD.keys(), ControlNames.KEYBOARD.keys())
	var mark := RegEx.create_from_string("\\{([a-z_]+)\\}")
	var found := mark.search_all(FileAccess.get_file_as_string(TABLE))
	assert_true(found.size() > 40)
	for hit in found:
		assert_true(ControlNames.KEYBOARD.has(hit.get_string(1)), hit.get_string())
