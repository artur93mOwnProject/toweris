class_name EncounterSpots
extends RefCounted
## Skąd wyskakują potwory z losowej walki: wolne kratki blisko bohatera, najpierw przed nim.
## Potem i tak wybiegają na arenę (BattleStage), więc to tylko ich punkt startu.

const DISTANCE := 3  ## jak daleko od bohatera szukać
const MIN_DISTANCE := 2


## `count` kratek dla potworów; `can_stand`: (cell: Vector2i) -> bool. Gdy brakuje wolnych, powtarza
## ostatnią (a gdy nie ma żadnej: kratkę przed bohaterem).
static func find(hero_cell: Vector2i, facing: Vector2i, count: int, can_stand: Callable) -> Array[Vector2i]:
	var candidates: Array[Vector2i] = []
	for y in range(-DISTANCE, DISTANCE + 1):
		for x in range(-DISTANCE, DISTANCE + 1):
			var offset := Vector2i(x, y)
			if maxi(absi(x), absi(y)) >= MIN_DISTANCE:
				candidates.append(offset)
	var ahead := Vector2(facing) * MIN_DISTANCE
	candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return Vector2(a).distance_squared_to(ahead) < Vector2(b).distance_squared_to(ahead))
	var spots: Array[Vector2i] = []
	for offset in candidates:
		if spots.size() == count:
			break
		if can_stand.call(hero_cell + offset):
			spots.append(hero_cell + offset)
	while spots.size() < count:
		spots.append(spots.back() if not spots.is_empty() else hero_cell + facing)
	return spots
