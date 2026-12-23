extends TestCase
## Mały bohater mapy świata ma te same animacje co pełny, a każda mapa ma nazwę dla zakładki Mapa.

const MINI := preload("res://data/sprites/hero_mini_frames.tres")
const MAPS_DIR := "res://scenes/world"


func test_mini_hero_has_every_walking_animation() -> void:
	for direction: String in Hero.DIRECTION_NAMES.values():
		for gait: String in [Hero.IDLE, Hero.WALK, Hero.RUN]:
			assert_true(MINI.has_animation(gait + direction), gait + direction)


func test_every_map_has_a_translated_name() -> void:
	var csv := FileAccess.get_file_as_string("res://locale/translations.csv")
	for file in DirAccess.get_files_at(MAPS_DIR):
		if file.get_extension() == "tscn":
			var key := "MAP_" + file.get_basename().to_upper()
			assert_true(csv.contains("\n%s," % key), "brak nazwy mapy %s" % key)
