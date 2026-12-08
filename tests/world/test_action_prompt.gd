extends TestCase
## Testy miejsca dymka z klawiszem akcji i granic grafiki obiektu (SpriteBounds).

const BOUNDS := Rect2(-10, -30, 20, 36)


func test_prompt_stays_on_the_far_side_of_the_object() -> void:
	var size := Vector2(30, 14)
	assert_eq(ActionPromptLayout.position(BOUNDS, size, Vector2i.UP), Vector2(12, -30))
	assert_eq(ActionPromptLayout.position(BOUNDS, size, Vector2i.LEFT), Vector2(-42, -30))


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
