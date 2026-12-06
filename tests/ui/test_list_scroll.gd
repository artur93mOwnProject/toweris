extends TestCase
## Testy przewijania listy: okno idzie za kursorem tylko wtedy, gdy kursor z niego wychodzi.


func test_short_list_never_scrolls() -> void:
	var scroll := ListScroll.new(8)
	scroll.follow(4, 5)
	assert_eq(scroll.top, 0)
	assert_eq(scroll.shown(5), 5)
	assert_false(scroll.more_above())
	assert_false(scroll.more_below(5))


func test_window_follows_cursor_down_and_up() -> void:
	var scroll := ListScroll.new(8)
	scroll.follow(7, 20)
	assert_eq(scroll.top, 0, "ostatni widoczny wiersz")
	scroll.follow(8, 20)
	assert_eq(scroll.top, 1, "krok w dół przesuwa o jeden")
	scroll.follow(5, 20)
	assert_eq(scroll.top, 1, "w oknie nic się nie rusza")
	scroll.follow(0, 20)
	assert_eq(scroll.top, 0)
	assert_true(scroll.more_below(20))


func test_wrap_jumps_to_the_ends() -> void:
	var scroll := ListScroll.new(8)
	scroll.follow(19, 20)
	assert_eq(scroll.top, 12, "z początku na koniec: ostatnie 8 wierszy")
	assert_true(scroll.more_above())
	assert_false(scroll.more_below(20))
	scroll.follow(0, 20)
	assert_eq(scroll.top, 0)
