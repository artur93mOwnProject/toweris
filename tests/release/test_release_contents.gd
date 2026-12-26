extends TestCase
## Wydana gra nie zawiera tools/, tests/, art/ ani docs/ (export_presets.cfg), więc skrypty gry nie mogą
## używać klas ani plików z tych katalogów: w edytorze by działały, a u gracza już nie.

const GAME := "res://scripts"
const LEFT_OUT := ["res://tools/", "res://tests/", "res://art/", "res://docs/"]


func test_game_scripts_do_not_need_development_files() -> void:
	var outside: Array[String] = []
	for entry in ProjectSettings.get_global_class_list():
		if LEFT_OUT.any(func(dir: String) -> bool: return (entry["path"] as String).begins_with(dir)):
			outside.append(entry["class"])
	assert_false(outside.is_empty(), "lista klas jest pusta: uruchom import")
	var needed := RegEx.create_from_string("\\b(%s)\\b|res://(tools|tests|art|docs)/" % "|".join(outside))
	var scripts := _scripts(GAME)
	assert_true(scripts.size() > 100, "skrypty gry")
	for path in scripts:
		var code := ""
		for line in FileAccess.get_file_as_string(path).split("\n"):
			code += line.get_slice("#", 0) + "\n"
		code = RegEx.create_from_string("&\"[^\"]*\"").sub(code, "", true)  # nazwy węzłów to nie klasy
		var found := needed.search(code)
		assert_true(found == null, "%s używa %s" % [path, found.get_string() if found else ""])


func test_every_preset_leaves_development_files_out() -> void:
	var presets := ConfigFile.new()
	assert_eq(presets.load("res://export_presets.cfg"), OK)
	for i in 3:
		var excluded: String = presets.get_value("preset.%d" % i, "exclude_filter")
		for dir: String in LEFT_OUT:
			assert_true(excluded.contains(dir.trim_prefix("res://") + "*"), "preset %d: %s" % [i, dir])


func _scripts(dir: String) -> PackedStringArray:
	var found := PackedStringArray()
	for sub in DirAccess.get_directories_at(dir):
		found.append_array(_scripts(dir.path_join(sub)))
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			found.append(dir.path_join(file))
	return found
