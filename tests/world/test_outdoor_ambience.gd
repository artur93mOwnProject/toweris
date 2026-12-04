extends TestCase
## Plenery (mapa przed domem, las) mają klimat: światło, cienie chmur, pyłki.

const OUTDOOR_MAPS: Array[String] = ["res://scenes/world/home.tscn", "res://scenes/world/forest_1.tscn"]
const AMBIENCE_SCENE := "res://scenes/world/ambience/outdoor_ambience.tscn"


func test_outdoor_maps_have_ambience() -> void:
	for path in OUTDOOR_MAPS:
		var map := (load(path) as PackedScene).instantiate()
		var found := map.get_children().any(func(c: Node) -> bool: return c.scene_file_path == AMBIENCE_SCENE)
		assert_true(found, "%s: brak OutdoorAmbience" % path.get_file())
		map.free()
