class_name Soundtrack
extends Resource
## Co gra w danym miejscu (dane w data/audio/soundtrack.tres): nazwa sceny bez rozszerzenia -> utwór z assets/audio/music/
## i odgłosy z assets/audio/places/. Miejsce bez wpisu jest ciche.

enum Mood { NONE, NORMAL, BOSS, OVER }  ## OVER = już rozstrzygnięta: gra fanfara, muzyka milknie

@export var music: Dictionary[String, String] = {}
@export var places: Dictionary[String, String] = {}
@export var battle_music := ""
@export var boss_music := ""


## Utwór dla sceny `scene_path`, gdy trwa walka `battle`; pusty = cisza.
func music_for(scene_path: String, battle: Mood) -> String:
	match battle:
		Mood.NORMAL:
			return battle_music
		Mood.BOSS:
			return boss_music
		Mood.OVER:
			return ""
	return music.get(_place(scene_path), "")


## Odgłosy miejsca; pusty = brak.
func place_for(scene_path: String) -> String:
	return places.get(_place(scene_path), "")


static func _place(scene_path: String) -> String:
	return scene_path.get_file().get_basename()
