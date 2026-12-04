extends TestCase
## Testy maszyny do pisania.

var writer: Typewriter


func before_each() -> void:
	writer = Typewriter.new(10.0)  # 10 znaków na sekundę
	writer.reset(20)


func test_starts_with_nothing_visible() -> void:
	assert_eq(writer.visible_characters(), 0)
	assert_false(writer.is_done())


func test_update_reveals_characters_over_time() -> void:
	writer.update(0.5)
	assert_eq(writer.visible_characters(), 5)


func test_never_shows_more_than_total() -> void:
	writer.update(100.0)
	assert_eq(writer.visible_characters(), 20)
	assert_true(writer.is_done())


func test_finish_shows_whole_text() -> void:
	writer.finish()
	assert_eq(writer.visible_characters(), 20)
	assert_true(writer.is_done())


func test_reset_starts_new_text_from_zero() -> void:
	writer.finish()
	writer.reset(8)
	assert_eq(writer.visible_characters(), 0)
	assert_eq(writer.total, 8)


func test_empty_text_is_done_immediately() -> void:
	writer.reset(0)
	assert_true(writer.is_done())
