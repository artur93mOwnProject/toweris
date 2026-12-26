extends TestCase
## Spis portretów: twarz dobierana po imieniu mówcy.

const BOOK: PortraitBook = preload("res://data/portraits.tres")
const SIDE := 64
const DIALOGUES := "res://data/dialogues/"
const ANIMALS: Array[String] = ["NAME_HEN", "NAME_CAT", "NAME_DOG"]  ## mówią bez portretu


func test_speaker_has_a_face_and_the_narrator_does_not() -> void:
	assert_true(BOOK.portrait_for(_line("NAME_HERO")) != null)
	assert_true(BOOK.portrait_for(_line("")) == null)
	assert_true(BOOK.portrait_for(_line("NAME_NOBODY")) == null)


func test_portrait_in_the_line_wins() -> void:
	var line := _line("NAME_HERO")
	line.portrait = BOOK.portraits["NAME_MOM"]
	assert_eq(BOOK.portrait_for(line), BOOK.portraits["NAME_MOM"])


func test_mood_changes_the_face() -> void:
	var faces := {}
	for mood: String in ["calm", "joy", "surprise", "resolve"]:
		var line := _line("NAME_HERO")
		line.mood = mood
		faces[BOOK.portrait_for(line)] = true
	assert_eq(faces.size(), 4, "każda mina to inna grafika")


func test_speaker_without_the_mood_keeps_the_usual_face() -> void:
	var line := _line("NAME_MOM")
	line.mood = "joy"
	assert_eq(BOOK.portrait_for(line), BOOK.portraits["NAME_MOM"])


func test_every_person_who_talks_has_a_face() -> void:
	for file in ResourceLoader.list_directory(DIALOGUES):
		var dialogue := load(DIALOGUES + file) as Dialogue
		for line in dialogue.lines:
			if not line.is_narration() and line.speaker not in ANIMALS:
				assert_true(BOOK.portrait_for(line) != null, "%s: %s" % [file, line.speaker])


func test_portraits_fit_the_frame() -> void:
	for key in BOOK.portraits:
		var speaker := key.get_slice("/", 0)
		assert_eq(BOOK.portraits[key].get_size(), Vector2(SIDE, SIDE), key)
		assert_true(TranslationServer.translate(speaker) != StringName(speaker), "%s ma imię" % speaker)


func _line(speaker: String) -> DialogueLine:
	var line := DialogueLine.new()
	line.speaker = speaker
	return line
