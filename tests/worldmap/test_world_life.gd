extends TestCase
## Życie na mapie świata: klucz ptaków, dym z kominów i miejsca, w których stoją na mapie.

const WORLD := "res://scenes/world/world.tscn"


func test_flock_follows_its_leader() -> void:
	for direction: float in [1.0, -1.0]:
		var places := BirdFlock.formation(6, direction)
		assert_eq(places.size(), 6)
		for i in range(1, places.size()):
			assert_true(places[i].x * direction < places[0].x * direction, "reszta leci za prowadzącym")
			for j in i:
				assert_true(places[i].distance_to(places[j]) > 5.0, "ptaki się nie zlewają")


func test_smoke_rises_in_whole_pixels_and_fades() -> void:
	var last := 1.0
	for i in 10:
		var puff := ChimneySmoke.puff_at(ChimneySmoke.LIFE * i / 10.0, 0)
		assert_eq(Vector2(puff.x, puff.y), Vector2(puff.x, puff.y).round())
		assert_true(puff.y <= last)
		last = puff.y
	assert_eq(ChimneySmoke.puff_at(ChimneySmoke.LIFE * 0.97, 0).z, 0.0)


func test_world_has_smoke_over_both_towns() -> void:
	var map: Node = (load(WORLD) as PackedScene).instantiate()
	var smokes := map.get_children().filter(func(n: Node) -> bool: return n is ChimneySmoke)
	for town: String in ["ExitVillage", "ExitKohaku"]:
		var door: Vector2 = map.get_node(town).position
		assert_true(smokes.any(func(s: Node2D) -> bool: return s.position.distance_to(door) < 110.0), town)
	map.free()
