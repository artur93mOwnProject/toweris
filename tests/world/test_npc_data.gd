extends TestCase
## Test danych NPC (data/npcs/*.tres): każda rozmowa ma niepusty dialog.

const NPCS_DIR := "res://data/npcs"


func test_every_npc_rule_has_dialogue() -> void:
	var files := DirAccess.get_files_at(NPCS_DIR)
	assert_false(files.is_empty(), "brak danych w %s" % NPCS_DIR)
	for file in files:
		if not file.ends_with(".tres"):
			continue
		var talk := load(NPCS_DIR.path_join(file)) as NpcTalk
		assert_true(talk != null, "%s nie jest NpcTalk" % file)
		if talk == null:
			continue
		assert_false(talk.rules.is_empty(), "%s: brak rozmów" % file)
		for i in talk.rules.size():
			var dialogue := talk.rules[i].dialogue
			assert_false(dialogue == null or dialogue.is_empty(), "%s: rozmowa %d bez dialogu" % [file, i + 1])
