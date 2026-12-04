extends TestCase
## Testy kwestii dialogu: narrator i tłumaczenia.


func test_line_without_speaker_is_narration() -> void:
	var line := DialogueLine.new()
	assert_true(line.is_narration())
	assert_eq(line.speaker_name(), "")


func test_speaker_and_text_are_translated() -> void:
	var line := DialogueLine.new()
	line.speaker = "NAME_HERO"
	line.text = "CMD_ATTACK"
	assert_false(line.is_narration())
	assert_eq(line.speaker_name(), "Hero")
	assert_eq(line.message(), "Attack")
