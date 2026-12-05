extends SceneTree
## Buduje mapę „parter domu” z pokoju namalowanego w PixelLab w stylu pokoju bohatera
## (assets/rooms/house_ground/; tło = art/pixellab/rooms/house_ground/room_stairs_h.png z biegiem schodów,
## meble rozpakowane przez tools/art/extract_room.py).
## Kuchnia z salonem: palenisko z kotłem, kredens, stół ze stołkami, beczka, schody na piętro (pokój bohatera)
## i drzwi wyjściowe przed dom. Schody to jeden bieg wzdłuż tylnej ściany, w górę w prawo; nad nim
## na piętrze jest otwór schodów (HouseStairs, /wnetrza). Wchodzi się od dolnego stopnia z lewej. Mama stoi przy palenisku i zleca zadanie z drewnem.
## Łukowe drzwi w tylnej ścianie prowadzą do pokoju mamy (na razie zamknięte, namalowane w ścianie).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_house_ground.gd [-- --force]

const SCENE_PATH := "res://scenes/world/house_ground.tscn"
const ROOM_DIR := "res://assets/rooms/house_ground"
const TILESET_PATH := "res://scenes/world/house_ground_tileset.tres"

## Podłoga w pikselach obrazu (z get_room: „walkable”): pokój i drzwi wyjściowe w dolnej ścianie.
const WALKABLE_PX: Array[Rect2i] = [Rect2i(16, 48, 224, 192), Rect2i(112, 240, 32, 16)]
const FRONT_DOOR := Rect2i(7, 15, 2, 1)

## Kratki blokowane przez meble (kratki mapy); grafika stoi na lewej dolnej kratce.
const FOOTPRINTS := {
	"iron_cauldron": Rect2i(1, 3, 2, 3),  # palenisko z kotłem w rogu
	"wooden_dish_cupboard": Rect2i(5, 3, 3, 2),
	"wooden_dining_table": Rect2i(3, 8, 5, 3),
	"wooden_stool_left": Rect2i(2, 9, 1, 2),
	"wooden_stool_below_table": Rect2i(5, 11, 1, 1),
	"wooden_barrel": Rect2i(13, 9, 2, 2),
}

const MOM_SCENE := "res://scenes/world/npcs/mom.tscn"
const MOM := Vector2i(3, 5)  # przy palenisku

const HOME_MAP := "res://scenes/world/home.tscn"
const HOME_ARRIVAL := Vector2i(17, 13)  # przed drzwiami domu
const ROOM_MAP := "res://scenes/world/hero_room.tscn"


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	PaintedRoomBuilder.save_tileset(ROOM_DIR, TILESET_PATH)
	var map := MapBuilder.new("HouseGround", PaintedRoomBuilder.map_size(ROOM_DIR), 1, TILESET_PATH)
	var room := PaintedRoomBuilder.new(map, ROOM_DIR)
	room.paint(WALKABLE_PX, RoomLayout.cells_except(HouseStairs.GROUND_FLIGHT, HouseStairs.GROUND_ENTRY))
	room.add_pieces(FOOTPRINTS)
	map.add_object(MOM_SCENE, MOM)
	map.add_exit("ExitFrontDoor", FRONT_DOOR, HOME_MAP, HOME_ARRIVAL, Vector2i.DOWN)
	var bottom := HouseStairs.GROUND_ENTRY.position
	map.add_stairs("ExitStairs", HouseStairs.GROUND_ENTRY, ROOM_MAP, HouseStairs.UPPER_LANDING, Vector2i.DOWN,
		HouseStairs.UP, HouseStairs.ARRIVE_UPPER, HouseStairs.ground_lifts(bottom, HouseStairs.UP),
		HouseStairs.upper_lifts(StairWalk.start_for(HouseStairs.UPPER_LANDING, HouseStairs.ARRIVE_UPPER), HouseStairs.ARRIVE_UPPER))
	var arrival := FRONT_DOOR.position + Vector2i.UP
	map.add_hero(arrival)
	print("Przybycie z dworu: ", arrival, " (wpisz jako HOUSE_ARRIVAL w build_home.gd)")
	map.save(SCENE_PATH)
	quit()

