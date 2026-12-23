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
