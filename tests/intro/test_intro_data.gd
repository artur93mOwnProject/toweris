extends TestCase
## Test danych intro (data/intro/intro.tres): kadry mają obrazy, teksty mają tłumaczenia.

const INTRO_PATH := "res://data/intro/intro.tres"


func test_intro_has_slides_with_pictures() -> void:
	var intro := load(INTRO_PATH) as IntroSequence
	assert_true(intro != null, "brak %s" % INTRO_PATH)
	if intro == null:
		return
	assert_false(intro.slides.is_empty())
	for i in intro.slides.size():
		var slide := intro.slides[i]
		assert_true(slide.texture != null, "kadr %d bez obrazu" % (i + 1))
		assert_true(slide.duration > 0.0, "kadr %d bez czasu" % (i + 1))


func test_intro_texts_are_translated() -> void:
	var intro := load(INTRO_PATH) as IntroSequence
	if intro == null:
		return
	for i in intro.slides.size():
		for key in [intro.slides[i].text, intro.slides[i].title]:
			if not key.is_empty():
				assert_translated(key, "kadr %d" % (i + 1))


func test_intro_ends_with_dialogue() -> void:
	var intro := load(INTRO_PATH) as IntroSequence
	if intro:
		assert_false(intro.outro_dialogue == null or intro.outro_dialogue.is_empty(), "brak głosu mamy po intro")
