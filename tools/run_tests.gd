extends SceneTree
## Runner testów jednostkowych: znajduje pliki tests/**/test_*.gd (klasy dziedziczące
## po TestCase) i uruchamia w nich każdą metodę test_*. Używany przez skill /testy.
##
## Uruchomienie:
##   godot --headless --path . --script res://tools/run_tests.gd [-- filtr]
## filtr: fragment ścieżki pliku, np. "dialogue" uruchomi tylko tests/dialogue/...
## Kod wyjścia: 0 = wszystkie testy przeszły, 1 = jakiś test nie przeszedł.

const TESTS_DIR := "res://tests"
const FILE_PREFIX := "test_"
const METHOD_PREFIX := "test_"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var filter: String = args[0] if not args.is_empty() else ""
	var passed := 0
	var failed := 0
	for path in _find_test_files(TESTS_DIR):
		if filter != "" and path.findn(filter) == -1:
			continue
		var script := load(path) as GDScript
		# Błąd składni: load() zwraca skrypt, ale bez metod, więc testy znikałyby po cichu.
		if script == null or not script.can_instantiate():
			printerr("FAIL %s: nie da się wczytać skryptu (błąd składni?)" % path)
			failed += 1
			continue
		if script.get_global_name() == &"TestCase":
			continue  # klasa bazowa testów (tests/test_case.gd), nie plik z testami
		var methods := _test_methods(script)
		if methods.is_empty():
			printerr("FAIL %s: brak metod %s*" % [path, METHOD_PREFIX])
			failed += 1
			continue
		for method in methods:
			var failures := _run_test(script, method)
			if failures.is_empty():
				passed += 1
				print("PASS %s::%s" % [path.get_file(), method])
			else:
				failed += 1
				printerr("FAIL %s::%s" % [path.get_file(), method])
				for f in failures:
					printerr("     %s" % f)
	print("Testy: %d/%d przeszło" % [passed, passed + failed])
	quit(1 if failed > 0 else 0)


func _run_test(script: GDScript, method: String) -> PackedStringArray:
	var test: TestCase = script.new()
	test.before_each()
	test.call(method)
	test.after_each()
	return test.failures


func _test_methods(script: GDScript) -> PackedStringArray:
	var names := PackedStringArray()
	for m in script.get_script_method_list():
		var name: String = m["name"]
		if name.begins_with(METHOD_PREFIX) and not names.has(name):
			names.append(name)
	return names


func _find_test_files(dir_path: String) -> PackedStringArray:
	var found := PackedStringArray()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found
	for sub in dir.get_directories():
		found.append_array(_find_test_files(dir_path.path_join(sub)))
	for file in dir.get_files():
		if file.begins_with(FILE_PREFIX) and file.ends_with(".gd"):
			found.append(dir_path.path_join(file))
	found.sort()
	return found
