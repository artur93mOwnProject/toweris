extends SceneTree
## Buduje mapę „pokój bohatera” na piętrze domu z pokoju namalowanego w PixelLab
## (assets/rooms/hero_room/, rozpakowany przez tools/art/extract_room.py z poprawionego obrazu room_stairs_fix.png;
## surowe: art/pixellab/rooms/hero_room/). Tu bohater budzi się po intro.
## Schody na parter (scenes/world/house_ground.tscn) są w tym samym miejscu domu co bieg na parterze (/wnetrza):
## przy prawej ścianie otwór w podłodze z balustradą; górny stopień przy tylnej ścianie, wchodzi się z lewej.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hero_room.gd [-- --force]

const SCENE_PATH := "res://scenes/world/hero_room.tscn"
const ROOM_DIR := "res://assets/rooms/hero_room"
const TILESET_PATH := "res://scenes/world/hero_room_tileset.tres"

## Podłoga w pikselach obrazu (z get_room: „walkable”); dolna ściana jest zamknięta.
const WALKABLE_PX: Array[Rect2i] = [Rect2i(16, 48, 224, 192)]
const STAIRWELL := Rect2i(12, 3, 3, 6)  # otwór schodów z ramą i balustradą (kratki mapy)
const STAIRS_TOP := Rect2i(12, 3, 1, 1)  # górny stopień od strony pokoju: wejście = zejście na parter
const STAIRS_LANDING := Vector2i(11, 3)  # tu bohater staje po wejściu z parteru (obok górnego stopnia)
const BEDSIDE := Vector2i(5, 6)  # obok łóżka: tu bohater wstaje

## Kratki blokowane przez meble (kratki mapy); grafika stoi na lewej dolnej kratce.
const FOOTPRINTS := {
	"bed": Rect2i(1, 3, 4, 5),
	"bookshelf": Rect2i(5, 3, 2, 2),
	"round_table_with_books": Rect2i(7, 8, 3, 2),
	"stool": Rect2i(7, 10, 1, 1),
	"potted_plant": Rect2i(1, 13, 2, 2),
}

const GROUND_MAP := "res://scenes/world/house_ground.tscn"
const GROUND_ARRIVAL := Vector2i(13, 8)  # na parterze przy dolnym stopniu (build_house_ground.gd: STAIRS_FOOT)


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	PaintedRoomBuilder.save_tileset(ROOM_DIR, TILESET_PATH)
	var map := MapBuilder.new("HeroRoom", PaintedRoomBuilder.map_size(ROOM_DIR), 1, TILESET_PATH)
	var room := PaintedRoomBuilder.new(map, ROOM_DIR)
	room.paint(WALKABLE_PX, RoomLayout.cells_except(STAIRWELL, STAIRS_TOP))
	room.add_pieces(FOOTPRINTS)
	map.add_exit("ExitStairs", STAIRS_TOP, GROUND_MAP, GROUND_ARRIVAL, Vector2i.DOWN)
	map.add_hero(BEDSIDE)
	print("Przybycie z parteru: ", STAIRS_LANDING, " (wpisz jako ROOM_ARRIVAL w build_house_ground.gd)")
	map.save(SCENE_PATH)
	quit()
