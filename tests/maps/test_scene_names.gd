extends TestCase
## Zapisane sceny nie mają automatycznych nazw węzłów („@Node2D@12”). Godot nadaje je węzłom dodanym bez nazwy
## i nie sprawdza, czy są wolne: walka dodaje do mapy węzeł bez nazwy, a gdy trafi na tę samą nazwę co drzewo
## zapisane w mapie, drzewo wypada z listy dzieci, zostaje w grupie „blockers” i po zmianie mapy gra się wywraca.

const SCENE_DIRS: Array[String] = ["res://scenes/world/"]


func test_saved_maps_have_no_auto_generated_names() -> void:
	for path in _scenes():
		var bad := PackedStringArray()
		for line in FileAccess.get_file_as_string(path).split("\n"):
			if line.begins_with("[node name=\"@"):
				bad.append(line.get_slice("\"", 1))
		assert_eq(bad.size(), 0, "%s: %s" % [path, ", ".join(bad.slice(0, 5))])


func _scenes() -> Array[String]:
	var result: Array[String] = []
	for dir in SCENE_DIRS:
		for file in DirAccess.get_files_at(dir):
			if file.ends_with(".tscn"):
				result.append(dir + file)
	return result
