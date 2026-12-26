extends TestCase
## Test położenia okna dialogu: u góry, gdy okno na dole zasłoniłoby bohatera.


func test_hero_in_upper_part_keeps_box_at_bottom() -> void:
	assert_false(DialogueBox.covers_bottom(135.0), "środek ekranu")
	assert_false(DialogueBox.covers_bottom(DialogueBox.SCREEN.y - DialogueBox.MARGIN - DialogueBox.BOX_HEIGHT), "tuż nad oknem")


func test_hero_behind_bottom_box_moves_it_up() -> void:
	assert_true(DialogueBox.covers_bottom(DialogueBox.SCREEN.y - 8.0), "bohater przy dolnej krawędzi")


func test_portrait_sits_above_name_tab_for_bottom_box() -> void:
	var box := Rect2(19, 180, 440, DialogueBox.BOX_HEIGHT)
	var rect := DialogueBox.portrait_rect(box, false)
	assert_true(rect.end.y <= box.position.y + DialogueBox.NAME_TAB_OFFSET.y, "nad zakładką z imieniem")
	assert_eq(rect.position.x, box.position.x + DialogueBox.NAME_TAB_OFFSET.x, "równo z zakładką")
	assert_true(rect.position.y >= 0.0, "mieści się na ekranie")


func test_portrait_sits_below_top_box() -> void:
	var box := Rect2(19, 33, 440, DialogueBox.BOX_HEIGHT)
	var rect := DialogueBox.portrait_rect(box, true)
	assert_true(rect.position.y > box.end.y, "pod oknem")
	assert_true(rect.end.y <= DialogueBox.SCREEN.y, "mieści się na ekranie")


func test_portrait_frame_fits_portrait() -> void:
	var rect := DialogueBox.portrait_rect(Rect2(19, 180, 440, DialogueBox.BOX_HEIGHT), false)
	assert_eq(rect.size.x, DialogueBox.PORTRAIT_SIZE + DialogueBox.PORTRAIT_PADDING * 2.0)


func test_name_tab_grows_with_a_long_name() -> void:
	assert_eq(DialogueBox.name_tab_width(40.0), DialogueBox.NAME_TAB_SIZE.x, "krótkie imię: zwykła zakładka")
	assert_true(DialogueBox.name_tab_width(110.0) >= 110.0 + DialogueBox.NAME_TAB_PADDING * 2.0, "długie imię mieści się z marginesem")
