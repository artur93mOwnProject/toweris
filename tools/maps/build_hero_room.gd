extends SceneTree
## Buduje mapę „pokój bohatera” (wnętrze domu): łóżko, komoda, regał, stół, drzwi na dole.
## Tu bohater budzi się po intro; drzwi prowadzą przed dom (scenes/world/home.tscn).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hero_room.gd [-- --force]

const SCENE_PATH := "res://scenes/world/hero_room.tscn"
const ROOM := Rect2i(0, 0, 13, 10)  # razem ze ścianami
const DOOR := Vector2i(6, 9)  # przerwa w dolnej ścianie
const BEDSIDE := Vector2i(3, 2)  # obok łóżka: tu bohater wstaje

const HOME_MAP := "res://scenes/world/home.tscn"
const HOME_ARRIVAL := Vector2i(17, 13)  # przed drzwiami domu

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
	[RoomBuilder.ELEMENT, Rect2i(1, 0, 1, 1), Vector2i(11, 8)],  # beczka
]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := MapBuilder.new("HeroRoom", ROOM.size, 1, RoomBuilder.TILESET_PATH)
	var room := RoomBuilder.new(map)
	room.floor_tiles(ROOM, FLOOR_PATTERN)
	var door: Array[Vector2i] = [DOOR]
	room.walls(ROOM, WALL_FRAME, door)
	for item: Array in FURNITURE:
		room.furniture(item[0], item[1], item[2])
	map.add_exit("ExitDoor", Rect2i(DOOR, Vector2i.ONE), HOME_MAP, HOME_ARRIVAL, Vector2i.DOWN)
	map.add_hero(BEDSIDE)
	map.save(SCENE_PATH)
	quit()
