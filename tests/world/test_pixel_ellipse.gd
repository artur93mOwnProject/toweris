extends TestCase
## Testy elipsy w pikselach (cienie pod postaciami).


func test_rows_fill_height_and_stay_within_width() -> void:
	var rows := PixelEllipse.rows(Vector2i(18, 6))
	assert_eq(rows.size(), 6)
	for row in rows:
		assert_true(row.size.x <= 18, "pasek nie wychodzi poza szerokość")
		assert_eq(row.size.y, 1)


func test_rows_are_centered_and_widest_in_the_middle() -> void:
	var rows := PixelEllipse.rows(Vector2i(18, 6))
	assert_eq(rows[0].position.y, -3)
	assert_eq(rows[5].position.y, 2)
	for row in rows:
		assert_eq(row.position.x, -row.size.x / 2, "symetrycznie wokół środka")
	assert_true(rows[2].size.x > rows[0].size.x)
	assert_eq(rows[2].size.x, rows[3].size.x, "symetrycznie góra-dół")


func test_empty_size_gives_no_rows() -> void:
	assert_eq(PixelEllipse.rows(Vector2i(0, 4)).size(), 0)
	assert_eq(PixelEllipse.rows(Vector2i(10, 0)).size(), 0)
