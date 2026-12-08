extends TestCase
## Testy obrysu zaznaczonego obiektu (SpriteOutline) i granic jego grafiki (SpriteBounds).


func test_outline_surrounds_shape_even_at_the_texture_edge() -> void:
	var image := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	image.set_pixel(0, 0, Color.WHITE)
	var outline := SpriteOutline.of(image, Color.RED)
	assert_eq(outline.get_size(), Vector2i(3, 3))
	for side: Vector2i in SpriteOutline.SIDES:
		assert_eq(outline.get_pixelv(Vector2i.ONE + side), Color.RED)
	assert_eq(outline.get_pixel(1, 1).a, 0.0, "wnętrze zostaje puste")
	assert_eq(outline.get_pixel(0, 0).a, 0.0, "rogi bez obrysu")


func test_bounds_skip_transparent_margin_and_hidden_sprites() -> void:
	var image := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	image.set_pixel(8, 4, Color.WHITE)
	var node := Node2D.new()
	assert_eq(SpriteBounds.of(node), SpriteBounds.DEFAULT)
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.offset = Vector2(0, -12)
	node.add_child(sprite)
	assert_eq(SpriteBounds.of(node), Rect2(0, -16, 1, 1))  # -12 - 16/2 + 4
	sprite.visible = false
	assert_eq(SpriteBounds.of(node), SpriteBounds.DEFAULT)
	node.free()
