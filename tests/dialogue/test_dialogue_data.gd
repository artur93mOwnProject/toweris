extends TestCase
## Testy plików dialogów z data/dialogues: każdy się wczytuje, nie jest pusty
## i ma wszystkie klucze w tłumaczeniach (en i pl).

const DIALOGUES_DIR := "res://data/dialogues"
const LOCALES := ["en", "pl"]


func test_dialogue_files_exist() -> void:
	assert_false(_dialogue_paths().is_empty(), "brak plików w %s" % DIALOGUES_DIR)


func test_every_dialogue_loads_and_has_lines() -> void:
	for path in _dialogue_paths():
		var dialogue := load(path) as Dialogue
		assert_true(dialogue != null, "%s nie jest zasobem Dialogue" % path)
		if dialogue:
			assert_false(dialogue.is_empty(), "%s nie ma kwestii" % path)


func test_every_key_is_translated() -> void:
	for path in _dialogue_paths():
		var dialogue := load(path) as Dialogue
		if dialogue == null:
			continue
		for line in dialogue.lines:
			for key in [line.speaker, line.text]:
				if key.is_empty():
					continue
				for locale: String in LOCALES:
					var translation := TranslationServer.get_translation_object(locale)
					var found := translation != null and translation.get_message(key) != &""
					assert_true(found, "%s: brak klucza %s w języku %s" % [path.get_file(), key, locale])


func _dialogue_paths() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in DirAccess.get_files_at(DIALOGUES_DIR):
		if file.ends_with(".tres"):
			paths.append(DIALOGUES_DIR.path_join(file))
	return paths
