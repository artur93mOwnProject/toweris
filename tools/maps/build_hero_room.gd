extends SceneTree
## Buduje mapę „pokój bohatera” na piętrze domu z pokoju namalowanego w PixelLab
## (assets/rooms/hero_room/, rozpakowany przez tools/art/extract_room.py; surowe: art/pixellab/rooms/hero_room/).
## Tu bohater budzi się po intro; schody w prawym dolnym rogu prowadzą na parter (scenes/world/house_ground.tscn).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hero_room.gd [-- --force]

const SCENE_PATH := "res://scenes/world/hero_room.tscn"
const ROOM_DIR := "res://assets/rooms/hero_room"
const TILESET_PATH := "res://scenes/world/hero_room_tileset.tres"

## Podłoga w pikselach obrazu (z get_room: „walkable”): pokój i przejście w dolnej ścianie.
const WALKABLE_PX: Array[Rect2i] = [Rect2i(16, 48, 224, 192), Rect2i(208, 240, 32, 16)]
const STAIRS := Rect2i(9, 13, 4, 2)  # stopnie w dół (wejście na nie = zejście na parter)
const STAIRS_RIM: Array[Vector2i] = [Vector2i(8, 13), Vector2i(8, 14)]  # lewa poręcz schodów
const DOORWAY := Rect2i(13, 15, 2, 1)  # przejście w dolnej ścianie obok schodów, też na parter
const BEDSIDE := Vector2i(5, 6)  # obok łóżka: tu bohater wstaje

## Kratki blokowane przez meble (kratki mapy); grafika stoi na lewej dolnej kratce.
const FOOTPRINTS := {
	"bed": Rect2i(1, 3, 4, 5),
	"bookshelf": Rect2i(5, 3, 2, 2),
	"round_table_with_books": Rect2i(7, 8, 3, 2),
	"stool": Rect2i(7, 10, 1, 1),
	"potted_plant": Rect2i(1, 13, 2, 2),
	"cabinet_with_cloth": Rect2i(13, 4, 2, 5),
}

const GROUND_MAP := "res://scenes/world/house_ground.tscn"
const GROUND_ARRIVAL := Vector2i(11, 6)  # na parterze pod schodami w górę (build_house_ground.gd)


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	PaintedRoomBuilder.save_tileset(ROOM_DIR, TILESET_PATH)
	var map := MapBuilder.new("HeroRoom", PaintedRoomBuilder.map_size(ROOM_DIR), 1, TILESET_PATH)
	var room := PaintedRoomBuilder.new(map, ROOM_DIR)
	room.paint(WALKABLE_PX, STAIRS_RIM)
	room.add_pieces(FOOTPRINTS)
	map.add_exit("ExitStairs", STAIRS, GROUND_MAP, GROUND_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitDoorway", DOORWAY, GROUND_MAP, GROUND_ARRIVAL, Vector2i.DOWN)
	map.add_hero(BEDSIDE)
	print("Przybycie z parteru: ", STAIRS.position + Vector2i.UP, " (wpisz jako ROOM_ARRIVAL w build_house_ground.gd)")
	map.save(SCENE_PATH)
	quit()
