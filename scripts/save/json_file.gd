class_name JsonFile
extends RefCounted
## Bezpieczny plik JSON w user://: zapis idzie najpierw do pliku tymczasowego, więc przerwany zapis
## nie niszczy poprzedniego. JSON przechowuje tylko proste dane, żadnych obiektów ani skryptów.

const TEMP := ".tmp"


## Zapisuje dane; false, gdy się nie udało (np. brak miejsca), wtedy stary plik zostaje bez zmian.
## `before_replace` (opcjonalnie) działa po udanym zapisie tymczasowym, tuż przed podmianą pliku.
static func write(path: String, data: Dictionary, before_replace := Callable()) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path + TEMP, FileAccess.WRITE)
	if file == null:
		return false
	var stored := file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	stored = stored and file.get_error() == OK
	file.close()
	if not stored:
		DirAccess.remove_absolute(path + TEMP)
		return false
	if before_replace.is_valid():
		before_replace.call()
	return DirAccess.rename_absolute(path + TEMP, path) == OK


## Słownik z pliku; pusty, gdy pliku nie ma albo to nie jest poprawny JSON.
static func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var bytes := FileAccess.get_file_as_bytes(path)
	var json := JSON.new()
	if json.parse(bytes.get_string_from_utf8()) != OK or not json.data is Dictionary:
		return {}
	return json.data
