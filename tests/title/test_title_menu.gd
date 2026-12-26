extends TestCase


func test_without_save_there_is_no_continue() -> void:
	var menu := TitleMenu.new(false)
	assert_false(menu.entries.has(TitleMenu.Entry.CONTINUE))
	assert_eq(menu.accept(), TitleMenu.Action.NEW_GAME, "bez zapisu nie ma o co pytać")


func test_cursor_starts_on_continue() -> void:
	assert_eq(TitleMenu.new(true).accept(), TitleMenu.Action.CONTINUE)


func test_new_game_asks_before_replacing_a_save() -> void:
	var menu := TitleMenu.new(true)
	menu.move(1)
	assert_eq(menu.accept(), TitleMenu.Action.NONE)
	assert_true(menu.confirming)
	menu.move(1)
	assert_eq(menu.accept(), TitleMenu.Action.NEW_GAME, "kursor nie rusza się przy pytaniu")


func test_cancel_keeps_the_save() -> void:
	var menu := TitleMenu.new(true)
	menu.move(1)
	menu.accept()
	menu.cancel()
	assert_eq(menu.accept(), TitleMenu.Action.NONE, "pyta od nowa")


func test_quit() -> void:
	var menu := TitleMenu.new(true)
	menu.move(-1)
	assert_eq(menu.accept(), TitleMenu.Action.QUIT)


func test_texts_are_translated() -> void:
	for key in ["TITLE_CONTINUE", "TITLE_NEW_GAME", "TITLE_QUIT", "TITLE_NEW_GAME_ASK", "TITLE_NEW_GAME_HINT",
			"TITLE_SAVE_PROBLEM", "SYSTEM_SAVE", "SYSTEM_SAVED", "SYSTEM_SAVE_FAILED", "SYSTEM_QUIT_ASK", "SYSTEM_QUIT_HINT"]:
		assert_translated(key)


func test_options_and_credits_are_always_available() -> void:
	for has_save: bool in [false, true]:
		var menu := TitleMenu.new(has_save)
		var actions: Array[TitleMenu.Action] = []
		for i in menu.entries.size():
			actions.append(menu.accept())
			menu.cancel()
			menu.move(1)
		assert_true(actions.has(TitleMenu.Action.OPTIONS) and actions.has(TitleMenu.Action.CREDITS))


## Każda mapa, na której da się zapisać grę, ma nazwę pod „Kontynuuj”.
func test_every_map_has_a_name_for_the_save_summary() -> void:
	for file in DirAccess.get_files_at("res://scenes/world"):
		if file.ends_with(".tscn"):
			assert_translated(SaveSummary.place_key("res://scenes/world/" + file))


func test_menu_texts_and_controls_are_translated() -> void:
	for entry: TitleMenu.Entry in TitleScreen.TEXTS:
		assert_translated(TitleScreen.TEXTS[entry])
	for key: String in SystemPage.TEXTS.values() + SystemPage.ASKS.values() + SystemPage.ASK_HINTS.values() + ControlsSheet.HEADERS:
		assert_translated(key)
	for row in ControlsSheet.ROWS:
		assert_translated(row[0])
		assert_true(ControlNames.KEYBOARD.has(row[1]) and ControlNames.PAD.has(row[1]), row[1])
