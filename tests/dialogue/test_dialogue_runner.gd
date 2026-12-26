extends TestCase
## Testy przebiegu dialogu (bez okna).

var runner: DialogueRunner
var started: Array[DialogueLine] = []
var finished_count := 0


func before_each() -> void:
	runner = DialogueRunner.new(Typewriter.new(10.0))
	runner.line_started.connect(func(line: DialogueLine) -> void: started.append(line))
	runner.finished.connect(func() -> void: finished_count += 1)


func after_each() -> void:
	runner = null  # sygnały runnera trzymają ten test: zrywamy cykl referencji


func test_start_shows_first_line() -> void:
	var dialogue := _dialogue(["Hello", "Bye"])
	runner.start(dialogue)
	assert_true(runner.is_running())
	assert_eq(runner.current_line(), dialogue.lines[0])
	assert_eq(started.size(), 1)


func test_confirm_while_typing_finishes_text_without_advancing() -> void:
	var dialogue := _dialogue(["Hello", "Bye"])
	runner.start(dialogue)
	runner.confirm()
	assert_true(runner.typewriter.is_done())
	assert_eq(runner.current_line(), dialogue.lines[0])


func test_confirm_after_typing_advances_to_next_line() -> void:
	var dialogue := _dialogue(["Hello", "Bye"])
	runner.start(dialogue)
	runner.update(10.0)
	runner.confirm()
	assert_eq(runner.current_line(), dialogue.lines[1])
	assert_eq(runner.typewriter.visible_characters(), 0, "nowa kwestia pisze się od początku")


func test_confirm_on_last_line_finishes_once() -> void:
	runner.start(_dialogue(["Only"]))
	runner.update(10.0)
	runner.confirm()
	runner.confirm()  # kolejne naciśnięcia po końcu nic nie robią
	assert_false(runner.is_running())
	assert_eq(runner.current_line(), null)
	assert_eq(finished_count, 1)


func test_empty_dialogue_finishes_immediately() -> void:
	runner.start(_dialogue([]))
	assert_false(runner.is_running())
	assert_eq(finished_count, 1)
	assert_eq(started.size(), 0)


func test_choice_waits_for_the_player_and_plays_the_reply() -> void:
	var dialogue := _dialogue(["Well?"])
	for flag: String in ["yes", "no"]:
		var choice := DialogueChoice.new()
		choice.flag = flag
		dialogue.choices.append(choice)
	dialogue.choices[1].reply = _dialogue(["Oh."])
	var picked: Array[String] = []
	runner.chosen.connect(func(choice: DialogueChoice) -> void: picked.append(choice.flag))
	runner.start(dialogue)
	runner.update(10.0)
	runner.confirm()
	assert_true(runner.is_choosing())
	runner.confirm()  # samo potwierdzenie nie pomija wyboru
	assert_eq(finished_count, 0)
	runner.choose(1)
	assert_eq(picked, ["no"] as Array[String])
	assert_eq(runner.current_line().text, "Oh.")
	runner.update(10.0)
	runner.confirm()
	assert_eq(finished_count, 1)


func test_choice_without_reply_ends_the_talk() -> void:
	var dialogue := _dialogue(["Well?"])
	dialogue.choices.append(DialogueChoice.new())
	runner.start(dialogue)
	runner.update(10.0)
	runner.confirm()
	runner.choose(0)
	assert_eq(finished_count, 1)
	assert_false(runner.is_choosing())


func test_typewriter_length_matches_line() -> void:
	runner.start(_dialogue(["Hello"]))
	assert_eq(runner.typewriter.total, 5)


func _dialogue(texts: Array) -> Dialogue:
	var dialogue := Dialogue.new()
	for t: String in texts:
		var line := DialogueLine.new()
		line.text = t
		dialogue.lines.append(line)
	return dialogue
