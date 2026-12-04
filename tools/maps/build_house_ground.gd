extends SceneTree
## Buduje mapę „parter domu”: salon z kuchnią, pokój mamy, łazienka, schody na piętro
## (pokój bohatera) i drzwi wyjściowe przed dom. Mama stoi przy piecu i zleca zadanie z drewnem.
##
##   +-----------------+------+
##   | kuchnia   schody| mama |
##   |                 +--  --+
##   |  stół (salon)   |łazien|
##   +------ drzwi ----+------+
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_house_ground.gd [-- --force]

const SCENE_PATH := "res://scenes/world/house_ground.tscn"
const HOUSE := Rect2i(0, 0, 19, 12)  # razem ze ścianami zewnętrznymi
const PARTITION_X := 12  # ściana między salonem a pokojami po prawej
const PARTITION_Y := 6  # ściana między pokojem mamy a łazienką
const FRONT_DOOR := Vector2i(6, 11)
const MOM_DOOR := Vector2i(PARTITION_X, 3)
const BATH_DOOR := Vector2i(PARTITION_X, 9)
const STAIRS_UP := Vector2i(10, 1)
const BATHROOM := Rect2i(PARTITION_X + 1, PARTITION_Y + 1, 5, 4)  # podłoga łazienki

const HOME_MAP := "res://scenes/world/home.tscn"
const HOME_ARRIVAL := Vector2i(17, 13)  # przed drzwiami domu
const ROOM_MAP := "res://scenes/world/hero_room.tscn"
const ROOM_ARRIVAL := Vector2i(9, 12)  # w pokoju bohatera nad schodami w dół (build_hero_room.gd)

const FLOOR_PATTERN := Rect2i(0, 12, 4, 4)  # żółte kamienie z deskami
const BATH_FLOOR_PATTERN := Rect2i(11, 0, 3, 4)  # jasne płyty
const WALL_FRAME := Vector2i(0, 6)  # brązowa rama ścian
const STAIRS_UP_TILE := Rect2i(8, 12, 1, 1)
const MOM_SCENE := "res://scenes/world/npcs/mom.tscn"
const MOM := Vector2i(1, 2)  # przy piecu w kuchni

const FURNITURE := [
	# kuchnia przy górnej ścianie
	[RoomBuilder.ELEMENT, Rect2i(12, 0, 1, 1), Vector2i(1, 1)],  # piec
	[RoomBuilder.ELEMENT, Rect2i(5, 1, 1, 1), Vector2i(2, 1)],  # kocioł z jedzeniem
	[RoomBuilder.ELEMENT, Rect2i(7, 0, 1, 1), Vector2i(3, 1)],  # szafka z naczyniami
	[RoomBuilder.ELEMENT, Rect2i(10, 0, 1, 1), Vector2i(4, 1)],  # blat
	[RoomBuilder.ELEMENT, Rect2i(1, 0, 1, 1), Vector2i(5, 1)],  # beczka
	# salon
	[RoomBuilder.ELEMENT, Rect2i(2, 10, 3, 1), Vector2i(4, 5)],  # stół
	[RoomBuilder.ELEMENT, Rect2i(5, 7, 1, 1), Vector2i(4, 6)],  # stołek
	[RoomBuilder.ELEMENT, Rect2i(5, 7, 1, 1), Vector2i(6, 6)],  # stołek
	[RoomBuilder.ELEMENT, Rect2i(0, 7, 1, 2), Vector2i(1, 8)],  # roślina
	# pokój mamy
	[RoomBuilder.BED, Rect2i(7, 3, 2, 3), Vector2i(16, 1)],  # niebieskie łóżko
	[RoomBuilder.ELEMENT, Rect2i(6, 7, 2, 2), Vector2i(13, 1)],  # komoda
	[RoomBuilder.ELEMENT, Rect2i(0, 7, 1, 2), Vector2i(13, 4)],  # roślina
	# łazienka
	[RoomBuilder.ELEMENT, Rect2i(6, 1, 1, 1), Vector2i(14, 8)],  # balia do kąpieli
	[RoomBuilder.ELEMENT, Rect2i(5, 0, 1, 1), Vector2i(17, 7)],  # miska z wodą
	[RoomBuilder.ELEMENT, Rect2i(1, 11, 1, 1), Vector2i(16, 10)],  # szafka
]
const DECORATIONS := [
	[RoomBuilder.ELEMENT, STAIRS_UP_TILE, STAIRS_UP],
	[RoomBuilder.ELEMENT, Rect2i(8, 10, 1, 1), Vector2i(8, 9)],  # dywanik
]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := MapBuilder.new("HouseGround", HOUSE.size, 1, RoomBuilder.TILESET_PATH)
	var room := RoomBuilder.new(map)
	room.floor_tiles(HOUSE, FLOOR_PATTERN)
	room.floor_tiles(BATHROOM, BATH_FLOOR_PATTERN)
	var front: Array[Vector2i] = [FRONT_DOOR]
	room.walls(HOUSE, WALL_FRAME, front)
	var doors: Array[Vector2i] = [MOM_DOOR, BATH_DOOR]
	room.wall_line(Vector2i(PARTITION_X, 1), Vector2i(PARTITION_X, HOUSE.end.y - 2), WALL_FRAME, doors)
	room.wall_line(Vector2i(PARTITION_X + 1, PARTITION_Y), Vector2i(HOUSE.end.x - 2, PARTITION_Y), WALL_FRAME)
	room.furnish(FURNITURE)
	for item: Array in DECORATIONS:
		room.decoration(item[0], item[1], item[2])
	map.add_object(MOM_SCENE, MOM)
	map.add_exit("ExitFrontDoor", Rect2i(FRONT_DOOR, Vector2i.ONE), HOME_MAP, HOME_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitStairs", Rect2i(STAIRS_UP, Vector2i.ONE), ROOM_MAP, ROOM_ARRIVAL, Vector2i.UP)
	map.add_hero(FRONT_DOOR + Vector2i.UP)
	map.save(SCENE_PATH)
	quit()
