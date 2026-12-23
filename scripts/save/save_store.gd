class_name SaveStore
extends RefCounted
## Pliki zapisu w podanym katalogu: jeden zapis gracza i jeden autozapis, każdy z kopią poprzedniego.
## Uszkodzony plik zastępuje kopia. Pliku uszkodzonego albo z nowszej wersji gry nowy zapis nie kasuje,
## tylko odkłada obok.

enum Slot { MANUAL, AUTO }
enum Status { MISSING, OK, DAMAGED, NEWER }

const REAL_DIR := "user://saves"
const DEV_DIR := "user://saves_dev"  ## start `-- --boss` i mapa uruchomiona wprost z edytora
const TEST_DIR := "user://saves_test"  ## narzędzia i testy (`--script`)
const FILES: Dictionary[Slot, String] = {Slot.MANUAL: "manual.json", Slot.AUTO: "auto.json"}
const BACKUP := ".bak"
const ASIDE: Dictionary[Status, String] = {Status.OK: BACKUP, Status.DAMAGED: ".damaged", Status.NEWER: ".newer"}

var _dir: String


func _init(dir: String) -> void:
	_dir = dir


## Katalog zapisów: próby i testy nigdy nie piszą do prawdziwego zapisu gracza.
static func dir_for(run_by_tool: bool, dev_start: bool) -> String:
	if run_by_tool:
		return TEST_DIR
	return DEV_DIR if dev_start else REAL_DIR


func path_of(slot: Slot) -> String:
	return _dir.path_join(FILES[slot])


## Zapisuje grę; false = nie udało się, poprzedni zapis zostaje.
func write(slot: Slot, data: SaveData) -> bool:
	var path := path_of(slot)
	return JsonFile.write(path, SaveCodec.encode(data), _put_aside.bind(path))


## Zapis z miejsca (albo jego kopia, gdy plik jest nie do odczytania); null = nie ma czego wczytać.
func read(slot: Slot) -> SaveData:
	var path := path_of(slot)
	var data := SaveCodec.decode(JsonFile.read(path))
	return data if data else SaveCodec.decode(JsonFile.read(path + BACKUP))


## Najnowszy zapis, który da się wczytać (gracza albo automatyczny); null = brak.
func latest() -> SaveData:
	var newest: SaveData = null
	for slot: Slot in FILES:
		var data := read(slot)
		if data and (newest == null or data.saved_at > newest.saved_at):
			newest = data
	return newest


## Czy któregoś pliku nie da się odczytać (uszkodzony albo z nowszej gry); gracz powinien o tym wiedzieć.
func has_problem() -> bool:
	return FILES.keys().any(func(slot: Slot) -> bool:
		return status(path_of(slot)) in [Status.DAMAGED, Status.NEWER])


static func status(path: String) -> Status:
	if not FileAccess.file_exists(path):
		return Status.MISSING
	var source := JsonFile.read(path)
	if SaveCodec.version_of(source) > SaveCodec.VERSION:
		return Status.NEWER
	return Status.OK if SaveCodec.decode(source) else Status.DAMAGED


## Robi miejsce na nowy plik: dobry stary zapis zostaje kopią, a niedający się odczytać trafia obok.
func _put_aside(path: String) -> void:
	var found := status(path)
	if ASIDE.has(found):
		DirAccess.rename_absolute(path, path + ASIDE[found])
