extends SceneTree
## Buduje wnętrza wioski Erabara z pokoi namalowanych w PixelLab (jak parter domu, build_house_ground.gd):
## sklep starca (scenes/world/shop.tscn, assets/rooms/shop/, wariant A) i chata mieszkańców
## (scenes/world/cottage.tscn, assets/rooms/cottage/, wariant B). Oba pokoje mają ten sam układ:
## podłoga w środku, drzwi w dolnej ścianie (kratki 7–8) prowadzące na ulicę wioski.
## Nowy sklep/chata = nowy wpis w ROOMS; mieszkańcy to obiekty z rozmową (`npcs`: scena, kratka, opcjonalnie kratki zasięgu rozmowy).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_village_rooms.gd [-- --force]

const VILLAGE_MAP := "res://scenes/world/village.tscn"
const WALKABLE_PX: Array[Rect2i] = [Rect2i(16, 48, 224, 192), Rect2i(112, 240, 32, 16)]
const DOOR := Rect2i(7, 15, 2, 1)
const ARRIVAL := Vector2i(7, 14)  # tuż za drzwiami (build_village.gd: ARRIVAL_*)

## Każdy pokój: nazwa mapy, plik, katalog grafik, kratka na ulicy przed drzwiami budynku i footprinty mebli (kratki mapy).
const ROOMS := [
	{
		"name": "Shop", "scene": "res://scenes/world/shop.tscn", "dir": "res://assets/rooms/shop",
		"tileset": "res://scenes/world/shop_tileset.tres", "street": Vector2i(44, 17),
		# za ladą; rozmowa nad blatem: kratki lady (2 rzędy niżej) w zasięgu
		"npcs": [["res://scenes/world/npcs/shopkeeper.tscn", Vector2i(7, 3), [Vector2i(-2, 2), Vector2i(-1, 2), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)]]],
		"footprints": {
			"counter_with_treasure_chest_and_bell": Rect2i(5, 4, 5, 2),
			"potion_shelf": Rect2i(12, 3, 3, 2),
			"barrels": Rect2i(1, 7, 2, 3),
			"apple_crates": Rect2i(12, 8, 3, 4),
			"grain_sacks": Rect2i(1, 13, 3, 2),
		},
	},
	{
		"name": "Cottage", "scene": "res://scenes/world/cottage.tscn", "dir": "res://assets/rooms/cottage",
		"tileset": "res://scenes/world/cottage_tileset.tres", "street": Vector2i(19, 22),
		"npcs": [["res://scenes/world/npcs/woman.tscn", Vector2i(6, 6)]],
		"footprints": {
			"potion_shelf": Rect2i(1, 3, 4, 1),
			"barrel_cluster": Rect2i(12, 3, 3, 3),
			"crate_stack_of_apples_left": Rect2i(1, 7, 2, 2),
			"crate_of_apples_middle": Rect2i(2, 8, 2, 2),
			"crate_of_apples_bottom": Rect2i(1, 9, 2, 1),
			"grain_sacks": Rect2i(1, 13, 3, 2),
			"wooden_table_with_papers": Rect2i(11, 8, 2, 6),
			"dried_herb_bundle": Rect2i(12, 2, 1, 1),  # wisi na ścianie
		},
	},
]


func _initialize() -> void:
	for room: Dictionary in ROOMS:
		if FileAccess.file_exists(room["scene"]) and not "--force" in OS.get_cmdline_user_args():
			push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % room["scene"])
			quit(1)
			return
	for room: Dictionary in ROOMS:
		_build(room)
	quit()


func _build(room: Dictionary) -> void:
	PaintedRoomBuilder.save_tileset(room["dir"], room["tileset"])
	var map := MapBuilder.new(room["name"], PaintedRoomBuilder.map_size(room["dir"]), 1, room["tileset"])
	var painted := PaintedRoomBuilder.new(map, room["dir"])
	painted.paint(WALKABLE_PX)
	painted.add_pieces(room["footprints"])
	for npc: Array in room["npcs"]:
		var obj := map.add_object(npc[0], npc[1])
		if npc.size() > 2:
			var reach: Array[Vector2i] = []
			reach.assign(npc[2])
			obj.set("reach_cells", reach)  # set() zamiast pola: skrypt narzędzia nie zna typu Interactable
	map.add_exit("ExitDoor", DOOR, VILLAGE_MAP, room["street"], Vector2i.DOWN)
	map.add_hero(ARRIVAL)
	map.save(room["scene"])
