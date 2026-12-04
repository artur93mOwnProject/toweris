extends SceneTree
## Ustawia fabułę prologu na mapie lasu (scenes/world/forest_1.tscn):
## - kłody do porąbania (zadanie mamy), każda z własną flagą `done_flag` (porąbana znika na zawsze),
## - slime'y-strażnicy przy kłodach (stoją w miejscu; dopóki żyją, kłody nie da się porąbać),
## - King Slime ukryty; wyskakuje z zasadzki (Ambush), gdy bohater z drewnem chce wyjść z lasu.
## Las jest ślepą polaną: bez wejścia do drzewa (Hanataka jest daleko).
## Narzędzie można uruchamiać wielokrotnie: najpierw usuwa stare kłody, zasadzkę i drzewo.
## Zgłasza błąd, gdy kratka kłody albo strażnika nie jest wolna.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/setup_forest_prologue.gd

const SCENE_PATH := "res://scenes/world/forest_1.tscn"
const LOG_SCENE := "res://scenes/world/objects/fallen_log.tscn"
const LOG_PREFIX := "FallenLog"
## Kłody: polany po bokach ścieżki do drzewa (ścieżka biegnie środkiem z dołu do góry).
const LOG_CELLS: Array[Vector2i] = [Vector2i(7, 9), Vector2i(29, 7), Vector2i(9, 19)]
## Strażnicy kłód (te same indeksy co LOG_CELLS): slime z mapy i kratka obok kłody, od strony dojścia.
const GUARD_NAMES: Array[String] = ["Slime3", "Slime2", "Slime5"]
const GUARD_CELLS: Array[Vector2i] = [Vector2i(8, 9), Vector2i(28, 7), Vector2i(9, 18)]
const GUARDED_DIALOGUE := "res://data/dialogues/log_guarded.tres"

const AMBUSH_NAME := "KingSlimeAmbush"
const AMBUSH_SCRIPT := "res://scripts/world/ambush.gd"
const AMBUSH_DIALOGUE := "res://data/dialogues/ambush_king_slime.tres"
const KING_DEFEATED_DIALOGUE := "res://data/dialogues/king_slime_defeated.tres"
const AMBUSH_TRIGGER := "firewood_collected"  # data/quests/firewood.tres: done_flag
const KING_DEFEAT_FLAG := "king_slime_defeated"
## Miejsce King Slime'a, gdy zasadzka nie znajdzie wolnej kratki przy bohaterze: ścieżka przy wyjściu.
const KING_FALLBACK_CELL := Vector2i(21, 20)
## Węzły wejścia do drzewa z pierwszej wersji lasu (usuwane).
const REMOVED_NODES: Array[String] = ["TreeExit", "ExitTree"]
## Ścieżka prowadziła do drzewa za górną krawędź mapy: zamykamy ją drzewami (kafelki 2×2).
const TREE_BLOCK_SOURCE := Vector2i(16, 0)  ## lewy górny róg wzorcowego drzewa na warstwie Obstacles
const PATH_END_TREES: Array[Vector2i] = [Vector2i(20, 0), Vector2i(22, 0)]

var _map: Node2D
var _ok := true


func _initialize() -> void:
	_map = (load(SCENE_PATH) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	_remove_old()
	_place_logs_and_guards()
	_setup_king_slime()
	_close_path_end()
	if _ok:
		var packed := PackedScene.new()
		packed.pack(_map)
		ResourceSaver.save(packed, SCENE_PATH)
		print("Zapisano ", SCENE_PATH)
	_map.free()
	quit(0 if _ok else 1)


func _remove_old() -> void:
	for child in _map.get_children():
		if child.name.begins_with(LOG_PREFIX) or child.name == AMBUSH_NAME or REMOVED_NODES.has(String(child.name)):
			_map.remove_child(child)
			child.free()


func _place_logs_and_guards() -> void:
	for i in LOG_CELLS.size():
		var log_node: Node2D = (load(LOG_SCENE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
		log_node.name = "%s%d" % [LOG_PREFIX, i + 1]
		log_node.set("done_flag", "forest_log_%d_chopped" % (i + 1))
		_add(log_node, LOG_CELLS[i])
		var guard: Node2D = _map.get_node(GUARD_NAMES[i])
		guard.set("wander", false)
		guard.set("defeat_flag", "forest_guard_%d_defeated" % (i + 1))
		_move(guard, GUARD_CELLS[i])
		log_node.set("guard", guard)
		log_node.set("guarded_dialogue", load(GUARDED_DIALOGUE))


func _setup_king_slime() -> void:
	var king: Node2D = _map.get_node("KingSlime")
	king.set("ambush_only", true)
	_move(king, KING_FALLBACK_CELL)
	king.set("defeat_flag", KING_DEFEAT_FLAG)
	king.set("defeat_dialogue", load(KING_DEFEATED_DIALOGUE))
	var ambush := Node.new()
	ambush.name = AMBUSH_NAME
	ambush.set_script(load(AMBUSH_SCRIPT))
	ambush.set("monster", king)
	ambush.set("trigger_flag", AMBUSH_TRIGGER)
	ambush.set("dialogue", load(AMBUSH_DIALOGUE))
	_map.add_child(ambush)
	ambush.owner = _map


func _close_path_end() -> void:
	var obstacles: TileMapLayer = _map.get_node("Obstacles")
	for corner in PATH_END_TREES:
		for offset: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
			var from := TREE_BLOCK_SOURCE + offset
			obstacles.set_cell(corner + offset, obstacles.get_cell_source_id(from), obstacles.get_cell_atlas_coords(from))


func _add(node: Node2D, cell: Vector2i) -> void:
	_check_free(cell)
	node.position = Grid.to_position(cell)
	_map.add_child(node)
	node.owner = _map


func _move(node: Node2D, cell: Vector2i) -> void:
	_check_free(cell)
	node.position = Grid.to_position(cell)


func _check_free(cell: Vector2i) -> void:
	var ground: TileMapLayer = _map.get_node("Ground")
	var obstacles: TileMapLayer = _map.get_node("Obstacles")
	if ground.get_cell_source_id(cell) == -1 or obstacles.get_cell_source_id(cell) != -1:
		push_error("Kratka %s nie jest wolna" % cell)
		_ok = false
