extends TestCase
## Podpisy miejsc na mapie świata: widać je z bliska i tylko nad prawdziwymi wejściami.

const WORLD := "res://scenes/world/world.tscn"


func test_sign_shows_only_near_the_hero() -> void:
	assert_eq(PlaceSign.alpha_at(1.0), 1.0)
	assert_eq(PlaceSign.alpha_at(PlaceSign.NONE + 1.0), 0.0)


func test_every_entrance_has_a_sign() -> void:
	var map: Node = (load(WORLD) as PackedScene).instantiate()
	var signs := map.get_children().filter(func(n: Node) -> bool: return n is PlaceSign)
	var exits := map.get_children().filter(func(n: Node) -> bool: return n is MapExit)
	assert_eq(signs.size(), exits.size())
	for exit: MapExit in exits:
		assert_true(signs.any(func(s: PlaceSign) -> bool: return Grid.to_cell(s.position) == Grid.to_cell(exit.position)), exit.name)
	map.free()
