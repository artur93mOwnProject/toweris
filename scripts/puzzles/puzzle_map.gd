class_name PuzzleMap
extends RefCounted
## Odczytuje stan zagadki z mapy w grze: które latarnie się palą, jak stoją lustra i gdzie jest woda.
## Wszystko wynika z flag fabularnych, więc zapis gry niczego więcej nie potrzebuje.

const LAMPS := "ember_lamps"
const MIRRORS := "amber_mirrors"
const FLOODS := "flood_zones"


static func light(tree: SceneTree, ground: TileMapLayer, walls: TileMapLayer) -> LightField:
	var lamps: Array[Vector2i] = []
	var sources := {}
	for lamp: EmberLamp in tree.get_nodes_in_group(LAMPS):
		if not lamp.is_lit():
			continue
		if lamp.beam == Vector2i.ZERO:
			lamps.append(Grid.to_cell(lamp.position))
		else:
			sources[Grid.to_cell(lamp.position)] = lamp.beam
	var mirrors := {}
	for mirror: AmberMirror in tree.get_nodes_in_group(MIRRORS):
		mirrors[Grid.to_cell(mirror.position)] = mirror.is_slash()
	return LightField.new(lamps, sources, mirrors, is_wall.bind(ground, walls))


static func is_wall(cell: Vector2i, ground: TileMapLayer, walls: TileMapLayer) -> bool:
	return ground.get_cell_source_id(cell) == -1 or walls.get_cell_source_id(cell) != -1


static func lit_count(tree: SceneTree) -> int:
	return tree.get_nodes_in_group(LAMPS).filter(func(lamp: EmberLamp) -> bool: return lamp.is_lit()).size()


static func is_flooded(tree: SceneTree, cell: Vector2i) -> bool:
	return tree.get_nodes_in_group(FLOODS).any(func(zone: FloodZone) -> bool: return zone.is_flooded() and zone.covers(cell))
