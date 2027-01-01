extends TestCase
## Testy skrzyń: otwarta dopiero po zabraniu skarbu, każda skrzynia w grze ma grafikę otwartej.

const GRANDMA := preload("res://data/talks/room_grandma_chest.tres")
const SCENES: Array[String] = ["res://scenes/world/objects/house_chest.tscn",
		"res://scenes/world/objects/hollow/journal_chest.tscn", "res://scenes/world/objects/ruins/ruins_chest.tscn"]


func test_chest_opens_only_after_its_flag() -> void:
	assert_false(Chest.is_opened(GRANDMA, func(_flag: String) -> bool: return false))
	assert_true(Chest.is_opened(GRANDMA, func(flag: String) -> bool: return flag == "grandma_chest_taken"))
	assert_false(Chest.is_opened(null, func(_flag: String) -> bool: return true))


func test_every_chest_scene_has_an_open_look() -> void:
	for path in SCENES:
		var chest := (load(path) as PackedScene).instantiate() as Chest
		assert_true(chest != null and chest.open_texture != null, path)
		chest.free()
