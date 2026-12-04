extends TestCase
## Test danych rozmów (data/talks/*.tres): każda rozmowa ma niepusty dialog.

const TALKS_DIR := "res://data/talks"


func test_every_talk_rule_has_dialogue() -> void:
	var files := DirAccess.get_files_at(TALKS_DIR)
	assert_false(files.is_empty(), "brak danych w %s" % TALKS_DIR)
	for file in files:
		if not file.ends_with(".tres"):
			continue
		var talk := load(TALKS_DIR.path_join(file)) as Talk
		assert_true(talk != null, "%s nie jest Talk" % file)
		if talk == null:
			continue
		assert_false(talk.rules.is_empty(), "%s: brak rozmów" % file)
		for i in talk.rules.size():
			var dialogue := talk.rules[i].dialogue
			assert_false(dialogue == null or dialogue.is_empty(), "%s: rozmowa %d bez dialogu" % [file, i + 1])
