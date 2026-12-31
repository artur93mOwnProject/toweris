extends TestCase
## Chmury nad nieodkrytymi krainami: zakrywają dokładnie to, czego gracz nie zna, a brzeg idzie po kłębach.

const SIZE := Vector2i(40, 30)


func test_clouds_leave_the_open_half_clear() -> void:
	var cover := WorldClouds.cover(_open_left(), _bank(1.0))
	assert_eq(cover.get_size(), SIZE)
	assert_eq(cover.get_pixel(3, 15).a, 0.0, "odkryte")
	assert_eq(cover.get_pixel(36, 15).a, 1.0, "nieodkryte")


func test_high_puffs_reach_further_over_the_edge() -> void:
	var flat := _cloudy(WorldClouds.cover(_open_left(), _bank(0.5)))
	var high := _cloudy(WorldClouds.cover(_open_left(), _bank(1.0)))
	assert_true(high > flat, "%d > %d" % [high, flat])


func test_every_entrance_has_a_mark() -> void:
	assert_eq(WorldMarks.for_map("res://scenes/world/village.tscn"), WorldMarks.TOWN)
	assert_eq(WorldMarks.for_map("res://scenes/world/unknown.tscn"), WorldMarks.PLACE)
	for rows: Array in WorldMarks.BY_MAP.values():
		for row: String in rows:
			for letter in row:
				assert_true(letter == "." or WorldMarks.COLORS.has(letter), letter)


func _cloudy(cover: Image) -> int:
	var count := 0
	for y in SIZE.y:
		for x in SIZE.x:
			count += int(cover.get_pixel(x, y).a == 1.0)
	return count


func _open_left() -> Image:
	var open := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_L8)
	open.fill_rect(Rect2i(0, 0, SIZE.x / 2, SIZE.y), Color.WHITE)
	return open


func _bank(alpha: float) -> Image:
	var bank := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	bank.fill(Color(1, 1, 1, alpha))
	return bank
