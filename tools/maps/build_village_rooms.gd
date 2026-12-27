extends SceneTree
## Buduje wnętrza wioski Erabara z pokoi namalowanych w PixelLab (jak parter domu, build_house_ground.gd):
## karczma w Kohaku (scenes/world/inn.tscn, assets/rooms/inn/), sklep starca (scenes/world/shop.tscn, assets/rooms/shop/, wariant A) i chata mieszkańców
## (scenes/world/cottage.tscn, assets/rooms/cottage/, wariant B). Oba pokoje mają ten sam układ:
## podłoga w środku, drzwi w dolnej ścianie (kratki 7–8) prowadzące na ulicę wioski.
## Nowy sklep/chata = nowy wpis w VillageRooms.ROOMS (`map`: mapa na zewnątrz); mieszkańcy to obiekty z rozmową (`npcs`: scena, kratka).
## Istniejące pokoje zostają nietknięte, chyba że podano --force.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_village_rooms.gd [-- --force]

const TALKS := "res://data/talks/room_%s.tres"
const CHEST := "res://scenes/world/objects/house_chest.tscn"
const WALKABLE_PX: Array[Rect2i] = [Rect2i(16, 48, 224, 192), Rect2i(112, 240, 32, 16)]
const DOOR := Rect2i(7, 15, 2, 1)

func _initialize() -> void:
	var force := "--force" in OS.get_cmdline_user_args()
	for room: Dictionary in VillageRooms.ROOMS:
		if force or not FileAccess.file_exists(room["scene"]):
			_build(room)
	quit()


func _build(room: Dictionary) -> void:
	PaintedRoomBuilder.save_tileset(room["dir"], room["tileset"])
	var map := MapBuilder.new(room["name"], PaintedRoomBuilder.map_size(room["dir"]), 1, room["tileset"])
	var painted := PaintedRoomBuilder.new(map, room["dir"])
	var walkable: Array[Rect2i] = []
	walkable.assign(room.get("walkable", WALKABLE_PX))
	painted.paint(walkable)
	painted.add_pieces(room["footprints"], _talks(room.get("talks", {})))
	if room.has("chest"):
		map.add_object(CHEST, room["chest"][0]).set("talk", load(TALKS % room["chest"][1]))
	for npc: Array in room["npcs"]:
		map.add_object(npc[0], npc[1])
	map.add_exit("ExitDoor", DOOR, room["map"], room["street"], Vector2i.DOWN)
	map.add_hero(VillageRooms.ARRIVAL)
	map.save(room["scene"])


## Rozmowy mebli: nazwa mebla -> Talk.
func _talks(names: Dictionary) -> Dictionary:
	var talks := {}
	for piece: String in names:
		talks[piece] = load(TALKS % names[piece])
	return talks
