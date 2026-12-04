extends TestCase
## Testy ruchu kamery na kadrze intro.

const VIEW := Vector2(480, 270)

var slide: IntroSlide


func before_each() -> void:
	slide = IntroSlide.new()
	slide.texture = PlaceholderTexture2D.new()
	(slide.texture as PlaceholderTexture2D).size = Vector2(640, 357)


func test_zoom_one_fills_screen_exactly() -> void:
	slide.zoom_from = 1.0
	var f := slide.framing(0.0, VIEW)
	assert_almost(f["scale"], 0.75633, 0.001, "640×357 wypełnia 480×270")
	assert_eq(f["position"], VIEW / 2.0)


func test_zoom_grows_over_time() -> void:
	slide.zoom_from = 1.0
	slide.zoom_to = 1.2
	assert_true(slide.framing(1.0, VIEW)["scale"] > slide.framing(0.0, VIEW)["scale"])


func test_image_always_covers_screen_while_panning() -> void:
	slide.zoom_from = 1.05
	slide.zoom_to = 1.2
	slide.pan = Vector2(1, -1)
	for i in 11:
		var f := slide.framing(i / 10.0, VIEW)
		var size: Vector2 = Vector2(640, 357) * float(f["scale"])
		var rect := Rect2(f["position"] - size / 2.0, size)
		assert_true(rect.grow(0.01).encloses(Rect2(Vector2.ZERO, VIEW)), "czarny brzeg przy postępie %.1f" % (i / 10.0))


func test_pan_moves_camera_toward_direction() -> void:
	slide.zoom_from = 1.2
	slide.zoom_to = 1.2
	slide.pan = Vector2(0, -1)  # kamera w górę = obraz w dół
	assert_true(slide.framing(1.0, VIEW)["position"].y > slide.framing(0.0, VIEW)["position"].y)


func test_title_center_uses_anchor_fraction() -> void:
	var slide := IntroSlide.new()
	slide.title_anchor = Vector2(0.25, 0.5)
	assert_eq(slide.title_center(Vector2(480, 270)), Vector2(120, 135))


func test_title_center_stays_on_screen() -> void:
	var slide := IntroSlide.new()
	slide.title_anchor = Vector2(-1, 2)
	assert_eq(slide.title_center(Vector2(480, 270)), Vector2(0, 270))


func test_title_appears_after_picture() -> void:
	var slide := IntroSlide.new()
	assert_almost(slide.title_alpha(0.0), 0.0)
	assert_true(slide.title_alpha(0.3) > 0.0 and slide.title_alpha(0.3) < 1.0, "tytuł w trakcie pojawiania się")
	assert_almost(slide.title_alpha(1.0), 1.0)


func test_title_image_scale_fits_title_width() -> void:
	var slide := IntroSlide.new()
	slide.title_image = PlaceholderTexture2D.new()
	slide.title_image.size = Vector2(750, 200)
	slide.title_width = 250.0
	assert_almost(slide.title_image_scale(), 1.0 / 3.0)


func test_title_image_scale_without_image_is_one() -> void:
	assert_almost(IntroSlide.new().title_image_scale(), 1.0)
