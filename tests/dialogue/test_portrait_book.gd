extends TestCase
## Spis portretów: twarz dobierana po imieniu mówcy.

const BOOK: PortraitBook = preload("res://data/portraits.tres")
const SIDE := 64


func test_speaker_has_a_face_and_the_narrator_does_not() -> void:
	assert_true(BOOK.portrait_for(_line("NAME_HERO")) != null)
	assert_true(BOOK.portrait_for(_line("")) == null)
	assert_true(BOOK.portrait_for(_line("NAME_NOBODY")) == null)


func test_portrait_in_the_line_wins() -> void:
	var line := _line("NAME_HERO")
	line.portrait = BOOK.portraits["NAME_MOM"]
	assert_eq(BOOK.portrait_for(line), BOOK.portraits["NAME_MOM"])


func test_portraits_fit_the_frame() -> void:
	for speaker in BOOK.portraits:
		assert_eq(BOOK.portraits[speaker].get_size(), Vector2(SIDE, SIDE), speaker)
		assert_true(TranslationServer.translate(speaker) != StringName(speaker), "%s ma imię" % speaker)


func _line(speaker: String) -> DialogueLine:
	var line := DialogueLine.new()
	line.speaker = speaker
	return line
