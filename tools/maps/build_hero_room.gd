extends SceneTree
## Buduje mapę „pokój bohatera” na piętrze domu z pokoju namalowanego w PixelLab
## (assets/rooms/hero_room/; tło = art/pixellab/rooms/hero_room/room_stairs_h.png z otworem schodów,
## meble rozpakowane przez tools/art/extract_room.py). Tu bohater budzi się po intro.
## Schody na parter: otwór nad biegiem z parteru wzdłuż tylnej ściany (HouseStairs, /wnetrza).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hero_room.gd [-- --force]

const SCENE_PATH := "res://scenes/world/hero_room.tscn"
const ROOM_DIR := "res://assets/rooms/hero_room"
const TILESET_PATH := "res://scenes/world/hero_room_tileset.tres"

## Podłoga w pikselach obrazu (z get_room: „walkable”); dolna ściana jest zamknięta.
const WALKABLE_PX: Array[Rect2i] = [Rect2i(16, 48, 224, 192)]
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


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	PaintedRoomBuilder.save_tileset(ROOM_DIR, TILESET_PATH)
	var map := MapBuilder.new("HeroRoom", PaintedRoomBuilder.map_size(ROOM_DIR), 1, TILESET_PATH)
	var room := PaintedRoomBuilder.new(map, ROOM_DIR)
	room.paint(WALKABLE_PX, RoomLayout.cells_except(HouseStairs.UPPER_WELL, HouseStairs.UPPER_ENTRY))
	room.add_pieces(FOOTPRINTS)
	var top := HouseStairs.UPPER_ENTRY.position
	map.add_stairs("ExitStairs", HouseStairs.UPPER_ENTRY, GROUND_MAP, HouseStairs.GROUND_FOOT, Vector2i.LEFT,
		HouseStairs.DOWN, HouseStairs.ARRIVE_GROUND, HouseStairs.upper_lifts(top, HouseStairs.DOWN),
		HouseStairs.ground_lifts(StairWalk.start_for(HouseStairs.GROUND_FOOT, HouseStairs.ARRIVE_GROUND), HouseStairs.ARRIVE_GROUND))
	map.add_hero(BEDSIDE)
	map.save(SCENE_PATH)
	quit()
