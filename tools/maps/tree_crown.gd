class_name TreeCrown
extends RefCounted
## Korony drzew mają ok. 5 kratek wysokości i zasłaniają to, co stoi za nimi (wyżej na mapie).
## Wspólna reguła generatora map i testów: czy drzewo zasłania środek kratki.

const TREE_PREFIX := "tree"


static func is_tree(obj: Node) -> bool:
	return obj is MapObject and obj.scene_file_path.get_file().begins_with(TREE_PREFIX)


## Drzewo `tree` (z ustawioną pozycją) stoi niżej niż `cell` i jego grafika sięga środka tej kratki.
static func hides(tree: MapObject, cell: Vector2i) -> bool:
	if Grid.to_cell(tree.position).y <= cell.y:
		return false
	var sprite: Sprite2D = tree.get_node("Sprite")
	var crown := Rect2(tree.position + sprite.position + sprite.get_rect().position, sprite.get_rect().size)
	return crown.has_point((Vector2(cell) + Vector2.ONE / 2.0) * Grid.TILE_SIZE)
