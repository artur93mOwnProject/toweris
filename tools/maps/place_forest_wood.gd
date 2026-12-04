extends SceneTree
## Wstawia kloce drewna do porąbania (zadanie mamy) na mapę lasu prologu (scenes/world/forest_1.tscn).
## Każdy kloc ma własną flagę `done_flag` (porąbany znika na zawsze). Narzędzie można uruchamiać
## wielokrotnie: najpierw usuwa stare kloce. Zgłasza błąd, gdy kratka nie jest wolną trawą.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/place_forest_wood.gd

const SCENE_PATH := "res://scenes/world/forest_1.tscn"
const LOG_SCENE := "res://scenes/world/objects/fallen_log.tscn"
const NAME_PREFIX := "FallenLog"
## Kratki kloców: polany po bokach ścieżki do drzewa (ścieżka biegnie środkiem z dołu do góry).
const CELLS: Array[Vector2i] = [Vector2i(7, 9), Vector2i(29, 7), Vector2i(9, 19)]


func _initialize() -> void:
	var map: Node2D = (load(SCENE_PATH) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	for child in map.get_children():
		if child.name.begins_with(NAME_PREFIX):
			map.remove_child(child)
			child.free()
	var ground: TileMapLayer = map.get_node("Ground")
	var obstacles: TileMapLayer = map.get_node("Obstacles")
	var ok := true
	for i in CELLS.size():
		var cell := CELLS[i]
		if ground.get_cell_source_id(cell) == -1 or obstacles.get_cell_source_id(cell) != -1:
			push_error("Kratka %s nie jest wolna" % cell)
			ok = false
			continue
		var log_node: Node2D = (load(LOG_SCENE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
		log_node.name = "%s%d" % [NAME_PREFIX, i + 1]
		log_node.set("done_flag", "forest_log_%d_chopped" % (i + 1))
		log_node.position = Grid.to_position(cell)
		map.add_child(log_node)
		log_node.owner = map
	if not ok:
		map.free()
		quit(1)
		return
	var packed := PackedScene.new()
	packed.pack(map)
	ResourceSaver.save(packed, SCENE_PATH)
	print("Zapisano ", SCENE_PATH, " z klocami na ", CELLS)
	map.free()
	quit()
