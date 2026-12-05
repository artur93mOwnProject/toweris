extends TestCase
## Testy szerokości okienka komunikatu: krótki tekst ma stałą szerokość, długi ma margines od ramki,
## za długi kończy się na krawędzi ekranu (i się zawija).


func test_short_text_keeps_min_width() -> void:
	assert_eq(MessageBox.fit_width(40.0, 460.0), MessageBox.MIN_WIDTH)


func test_long_text_gets_padding_on_both_sides() -> void:
	var text_width := 300.0
	assert_eq(MessageBox.fit_width(text_width, 460.0), text_width + MessageBox.PADDING.x * 2)


func test_text_exactly_filling_min_width_still_gets_padding() -> void:
	var text_width := MessageBox.MIN_WIDTH - 2.0
	assert_true(MessageBox.fit_width(text_width, 460.0) >= text_width + MessageBox.PADDING.x * 2,
		"tekst prawie tak szeroki jak okienko nie dotyka ramki")


func test_width_is_whole_pixels() -> void:
	assert_eq(MessageBox.fit_width(300.4, 460.0), 301.0 + MessageBox.PADDING.x * 2)


func test_too_long_text_stops_at_screen_edge() -> void:
	assert_eq(MessageBox.fit_width(900.0, 460.0), 460.0)
