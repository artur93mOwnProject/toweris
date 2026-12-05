class_name BattleStage
extends RefCounted
## Rozstawienie walki na mapie: bohater i potwór odskakują od siebie o kratkę (jeśli mają gdzie),
## żeby stanąć naprzeciw siebie z miejscem na wyskok do ciosu. Duży potwór stoi tam, gdzie stał.

## `can_stand`: funkcja (cell: Vector2i) -> bool. Zwraca [kratka bohatera, kratka potwora].
static func spots(hero_cell: Vector2i, monster_cell: Vector2i, monster_size: Vector2i, can_stand: Callable) -> Array[Vector2i]:
	var toward := AmbushSpot.direction(hero_cell, monster_cell)
	var hero_spot := hero_cell - toward
	var monster_spot := monster_cell + toward
	if not can_stand.call(hero_spot):
		hero_spot = hero_cell
	if monster_size != Vector2i.ONE or not can_stand.call(monster_spot):
		monster_spot = monster_cell
	return [hero_spot, monster_spot]
