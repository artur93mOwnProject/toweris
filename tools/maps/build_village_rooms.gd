extends SceneTree
## Buduje wnętrza wioski Erabara z pokoi namalowanych w PixelLab (jak parter domu, build_house_ground.gd):
## karczma w Kohaku (scenes/world/inn.tscn, assets/rooms/inn/), sklep starca (scenes/world/shop.tscn, assets/rooms/shop/, wariant A) i chata mieszkańców
## (scenes/world/cottage.tscn, assets/rooms/cottage/, wariant B). Oba pokoje mają ten sam układ:
## podłoga w środku, drzwi w dolnej ścianie (kratki 7–8) prowadzące na ulicę wioski.
## Nowy sklep/chata = nowy wpis w ROOMS (`map`: mapa na zewnątrz); mieszkańcy to obiekty z rozmową (`npcs`: scena, kratka).
## Istniejące pokoje zostają nietknięte, chyba że podano --force.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_village_rooms.gd [-- --force]

const VILLAGE_MAP := "res://scenes/world/village.tscn"
const KOHAKU_MAP := "res://scenes/world/kohaku.tscn"
const WALKABLE_PX: Array[Rect2i] = [Rect2i(16, 48, 224, 192), Rect2i(112, 240, 32, 16)]
const DOOR := Rect2i(7, 15, 2, 1)
const ARRIVAL := Vector2i(7, 14)  # tuż za drzwiami (build_village.gd: ARRIVAL_*)

## Każdy pokój: nazwa mapy, plik, katalog grafik, mapa i kratka na ulicy przed drzwiami budynku i footprinty mebli (kratki mapy).
const ROOMS := [
	{
		"name": "Inn", "scene": "res://scenes/world/inn.tscn", "dir": "res://assets/rooms/inn",
		"tileset": "res://scenes/world/inn_tileset.tres", "map": KOHAKU_MAP, "street": Vector2i(27, 18),
		# karczmarka stoi za barem, rozmowa przez blat (scena z zasięgiem rozmowy jak u sklepikarza)
		"npcs": [["res://scenes/world/npcs/innkeeper_counter.tscn", Vector2i(9, 5)]],
		"footprints": {
			"golden_kettle": Rect2i(1, 3, 3, 2),  # razem z kominkiem namalowanym na ścianie
			"stacked_firewood_logs": Rect2i(4, 3, 2, 2),
			"barrel_with_tap": Rect2i(7, 3, 1, 2),
			"mug_shelf_with_mugs": Rect2i(7, 3, 5, 2),
			"l_shaped_bar_counter": Rect2i(6, 3, 6, 5),  # z miejscem karczmarki za barem
			"stack_of_three_barrels": Rect2i(12, 3, 3, 3),
			"side_cabinet": Rect2i(13, 6, 2, 2),
			"bread_crate": Rect2i(13, 8, 2, 1),
			"round_wooden_table_with_pitcher": Rect2i(3, 10, 3, 2),
			"wooden_stool_by_left_table": Rect2i(2, 10, 1, 2),
			"wooden_stool_by_center_table": Rect2i(6, 11, 1, 1),
			"small_round_table_with_candle": Rect2i(11, 12, 2, 2),
			"wooden_stool_by_small_table": Rect2i(13, 12, 1, 2),
		},
	},
	{
		"name": "Shop", "scene": "res://scenes/world/shop.tscn", "dir": "res://assets/rooms/shop",
		"tileset": "res://scenes/world/shop_tileset.tres", "map": VILLAGE_MAP, "street": Vector2i(44, 17),
		# sklepikarz za ladą: scena z zasięgiem rozmowy nad blatem i grafiką przy samym blacie
		"npcs": [["res://scenes/world/npcs/shopkeeper_counter.tscn", Vector2i(7, 3)]],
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
		"tileset": "res://scenes/world/cottage_tileset.tres", "map": VILLAGE_MAP, "street": Vector2i(19, 22),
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
	var force := "--force" in OS.get_cmdline_user_args()
	for room: Dictionary in ROOMS:
		if force or not FileAccess.file_exists(room["scene"]):
			_build(room)
	quit()


func _build(room: Dictionary) -> void:
	PaintedRoomBuilder.save_tileset(room["dir"], room["tileset"])
	var map := MapBuilder.new(room["name"], PaintedRoomBuilder.map_size(room["dir"]), 1, room["tileset"])
	var painted := PaintedRoomBuilder.new(map, room["dir"])
	painted.paint(WALKABLE_PX)
	painted.add_pieces(room["footprints"])
	for npc: Array in room["npcs"]:
		map.add_object(npc[0], npc[1])
	map.add_exit("ExitDoor", DOOR, room["map"], room["street"], Vector2i.DOWN)
	map.add_hero(ARRIVAL)
	map.save(room["scene"])
