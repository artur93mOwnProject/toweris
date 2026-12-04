extends SceneTree
## Buduje mapę „pokój bohatera” na piętrze domu: łóżko, komoda, regał, stół, schody w dół.
## Tu bohater budzi się po intro; schody prowadzą na parter (scenes/world/house_ground.tscn).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hero_room.gd [-- --force]

const SCENE_PATH := "res://scenes/world/hero_room.tscn"
const ROOM := Rect2i(0, 0, 13, 10)  # razem ze ścianami
const STAIRS_DOWN := Vector2i(11, 8)  # w prawym dolnym rogu pokoju
const STAIRS_DOWN_TILE := Rect2i(8, 11, 1, 1)
const BEDSIDE := Vector2i(3, 2)  # obok łóżka: tu bohater wstaje

const GROUND_MAP := "res://scenes/world/house_ground.tscn"
const GROUND_ARRIVAL := Vector2i(10, 2)  # na parterze tuż pod schodami w górę

const FLOOR_PATTERN := Rect2i(0, 12, 4, 4)  # żółte kamienie z deskami
const WALL_FRAME := Vector2i(0, 6)  # brązowa rama ścian

## Meble: [źródło, prostokąt w atlasie, lewy górny róg w pokoju].
const FURNITURE := [
	[RoomBuilder.BED, Rect2i(0, 3, 2, 3), Vector2i(1, 1)],  # czerwone łóżko, wezgłowie przy ścianie
	[RoomBuilder.ELEMENT, Rect2i(6, 7, 2, 2), Vector2i(5, 1)],  # komoda
	[RoomBuilder.ELEMENT, Rect2i(8, 7, 2, 2), Vector2i(8, 1)],  # regał z książkami
	[RoomBuilder.ELEMENT, Rect2i(0, 7, 1, 2), Vector2i(11, 1)],  # roślina w doniczce
	[RoomBuilder.ELEMENT, Rect2i(2, 10, 3, 1), Vector2i(8, 5)],  # stół
	[RoomBuilder.ELEMENT, Rect2i(5, 7, 1, 1), Vector2i(9, 6)],  # stołek
	[RoomBuilder.ELEMENT, Rect2i(1, 0, 1, 1), Vector2i(1, 8)],  # beczka
]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := MapBuilder.new("HeroRoom", ROOM.size, 1, RoomBuilder.TILESET_PATH)
	var room := RoomBuilder.new(map)
	room.floor_tiles(ROOM, FLOOR_PATTERN)
	room.walls(ROOM, WALL_FRAME)
	room.furnish(FURNITURE)
	room.decoration(RoomBuilder.ELEMENT, STAIRS_DOWN_TILE, STAIRS_DOWN)
	map.add_exit("ExitStairs", Rect2i(STAIRS_DOWN, Vector2i.ONE), GROUND_MAP, GROUND_ARRIVAL, Vector2i.DOWN)
	map.add_hero(BEDSIDE)
	map.save(SCENE_PATH)
	quit()
