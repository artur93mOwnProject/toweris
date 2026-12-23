class_name SaveAssets
extends RefCounted
## Zasoby w pliku zapisu to same nazwy (np. „axe”), szukane tylko w stałych katalogach gry.
## Dzięki temu podmieniony plik zapisu nie wczyta niczego spoza danych gry.

const ITEMS := "res://data/items/"
const SKILLS := "res://data/skills/"
const BATTLERS := "res://data/battlers/"
const MAPS := "res://scenes/world/"


## Nazwa zasobu z katalogu `dir`; pusta, gdy zasób nie pochodzi z tego katalogu (np. powstał w kodzie).
static func id_of(resource: Resource, dir: String) -> String:
	if resource == null or resource.resource_path.get_base_dir() + "/" != dir:
		push_warning("Zapis pomija zasób spoza %s" % dir)
		return ""
	return resource.resource_path.get_file().get_basename()


static func item(id: String) -> Item:
	return _load(ITEMS, id) as Item


static func skill(id: String) -> Skill:
	return _load(SKILLS, id) as Skill


static func battler(id: String) -> BattlerStats:
	return _load(BATTLERS, id) as BattlerStats


static func map_id(path: String) -> String:
	return path.get_file().get_basename()


## Ścieżka mapy o tej nazwie; pusta, gdy takiej mapy nie ma.
static func map_path(id: String) -> String:
	var path := MAPS + id + ".tscn"
	return path if _is_name(id) and ResourceLoader.exists(path) else ""


static func _load(dir: String, id: String) -> Resource:
	var path := dir + id + ".tres"
	if not _is_name(id) or not ResourceLoader.exists(path):
		push_warning("Zapis zawiera nieznany zasób w %s" % dir)
		return null
	return load(path)


## Same litery, cyfry i podkreślenia: bez kropek i ukośników, czyli bez wyjścia z katalogu.
static func _is_name(id: String) -> bool:
	return id.is_valid_ascii_identifier()
