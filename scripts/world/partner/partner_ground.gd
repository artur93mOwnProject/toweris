class_name PartnerGround
extends RefCounted
## Którędy może iść towarzysz. Ściany i stałe rzeczy zapamiętuje raz, bo drogi szuka często, a zapory (korzenie,
## sok, przejścia, znikające rzeczy) sprawdza za każdym razem.

var _ground: TileMapLayer
var _obstacles: TileMapLayer
var _solid := {}
var _changing: Array[Node] = []


func _init(tree: SceneTree, ground: TileMapLayer, obstacles: TileMapLayer) -> void:
	_ground = ground
	_obstacles = obstacles
	for node in tree.get_nodes_in_group("blockers"):
		if _changes(node):
			_changing.append(node)
		else:
			for c: Vector2i in node.covered_cells():
				if node.blocks(c):
					_solid[c] = true


## `who`: zapora, którą trzyma otwartą tylko on, liczy się jako zamknięta.
func is_free(c: Vector2i, who: Partner) -> bool:
	if _solid.has(c) or _ground.get_cell_source_id(c) == -1 or _obstacles.get_cell_source_id(c) != -1:
		return false
	for node in _changing:
		if is_instance_valid(node) and node.is_in_group("blockers") and (node.blocks(c) or (node is PlateGate and node.closes_without(who, c))):
			return false
	return true


static func _changes(node: Node) -> bool:
	return not node is MapObject or node is RootGate or node is FloodZone or node is Townsperson \
			or (node is Interactable and not (node.done_flag.is_empty() and node.appear_flag.is_empty()))
