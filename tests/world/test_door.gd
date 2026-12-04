extends TestCase
## Testy drzwi na grafice budynku (dwie wersje grafiki: zamknięte i otwarte).


func _door() -> Door:
	var door := Door.new()
	door.texture = PlaceholderTexture2D.new()
	door.open_texture = PlaceholderTexture2D.new()
	door._ready()
	return door


func test_door_starts_closed() -> void:
	var door := _door()
	assert_false(door.is_open)
	door.free()


func test_open_and_close_swap_textures() -> void:
	var door := _door()
	var closed := door.texture
	door.set_open(true)
	assert_true(door.is_open)
	assert_eq(door.texture, door.open_texture, "otwarte drzwi")
	door.set_open(false)
	assert_eq(door.texture, closed, "z powrotem zamknięte")
	door.free()


func test_door_cell_is_where_it_stands() -> void:
	var door := _door()
	door.position = Grid.to_position(Vector2i(17, 12))
	assert_eq(door.cell(), Vector2i(17, 12))
	door.free()
