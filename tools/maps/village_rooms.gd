class_name VillageRooms
extends RefCounted
## Wnętrza domów w Erabarze i Kohaku: każdy dom z drzwiami ma tu wpis (projektant, 2026-12-27), bo zamknięte drzwi
## wyglądają jak błąd. Pokoje buduje build_village_rooms.gd, a wejścia na mapach wiosek build_village.gd i build_kohaku.gd.

const VILLAGE_MAP := "res://scenes/world/village.tscn"
const KOHAKU_MAP := "res://scenes/world/kohaku.tscn"
const ARRIVAL := Vector2i(7, 14)  ## we wnętrzu tuż za drzwiami

## Każdy pokój: nazwa mapy, plik, katalog grafik, mapa i kratka na ulicy przed drzwiami budynku i footprinty mebli (kratki mapy).
## Opcjonalnie: `walkable` (podłoga w pikselach, gdy pokój nie jest prostokątny), `talks` (mebel -> co bohater mówi, gdy go obejrzy:
## data/talks/room_<nazwa>.tres) i `chest` (kratka i rozmowa skrzyni).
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
	{
		"name": "Windmill", "scene": "res://scenes/world/windmill.tscn", "dir": "res://assets/rooms/windmill",
		"tileset": "res://scenes/world/windmill_tileset.tres", "map": VILLAGE_MAP, "street": Vector2i(6, 17),
		"walkable": [Rect2i(48, 48, 160, 32), Rect2i(16, 80, 224, 128), Rect2i(48, 208, 160, 32), Rect2i(112, 240, 32, 16)],
		"npcs": [],
		"footprints": {
			"flour_sacks": Rect2i(3, 3, 3, 2), "gear_wheel": Rect2i(6, 3, 4, 2), "millstone": Rect2i(1, 6, 5, 4),
			"worktable": Rect2i(1, 11, 3, 2), "drawers": Rect2i(13, 6, 2, 5),
		},
		"talks": {"flour_sacks": "mill_sacks", "gear_wheel": "mill_wheel", "millstone": "mill_stone", "drawers": "mill_note"},
	},
	{
		"name": "Lodge", "scene": "res://scenes/world/lodge.tscn", "dir": "res://assets/rooms/lodge",
		"tileset": "res://scenes/world/lodge_tileset.tres", "map": VILLAGE_MAP, "street": Vector2i(27, 36),
		"npcs": [],
		"footprints": {
			"bed": Rect2i(1, 3, 3, 6), "fireplace": Rect2i(9, 3, 4, 3), "firewood": Rect2i(13, 3, 2, 3),
			"workbench": Rect2i(13, 8, 2, 5), "chopping_block": Rect2i(13, 13, 2, 2),
		},
		"talks": {"bed": "lodge_bed", "fireplace": "lodge_fire", "workbench": "lodge_bench"},
		"chest": [Vector2i(6, 3), "lodge_chest"],
	},
	{
		"name": "FamilyHouse", "scene": "res://scenes/world/family_house.tscn", "dir": "res://assets/rooms/family_house",
		"tileset": "res://scenes/world/family_house_tileset.tres", "map": VILLAGE_MAP, "street": Vector2i(28, 17),
		"npcs": [],
		"footprints": {
			"bed": Rect2i(1, 3, 4, 4), "cupboard": Rect2i(12, 3, 3, 2), "dining_table": Rect2i(9, 7, 5, 3),
			"stool_left": Rect2i(8, 8, 1, 2), "stool_below": Rect2i(11, 10, 1, 2), "barrel": Rect2i(1, 9, 2, 2), "plant": Rect2i(1, 12, 2, 3),
		},
		"talks": {"bed": "family_bed", "cupboard": "family_cupboard", "dining_table": "family_table"},
	},
	{
		"name": "ScholarHouse", "scene": "res://scenes/world/scholar_house.tscn", "dir": "res://assets/rooms/scholar_house",
		"tileset": "res://scenes/world/scholar_house_tileset.tres", "map": VILLAGE_MAP, "street": Vector2i(54, 14),
		"npcs": [],
		"footprints": {
			"bookshelf_left": Rect2i(1, 3, 2, 2), "bookshelf_roots": Rect2i(3, 3, 2, 2), "bookshelf_blooms": Rect2i(7, 3, 2, 2),
			"bed": Rect2i(11, 3, 4, 4), "round_table": Rect2i(7, 8, 2, 2), "stool": Rect2i(6, 9, 1, 1), "plant": Rect2i(1, 12, 2, 3),
		},
		"talks": {"bookshelf_roots": "scholar_roots", "bookshelf_blooms": "scholar_blooms", "round_table": "scholar_table"},
		"chest": [Vector2i(13, 13), "scholar_chest"],
	},
	{
		"name": "GrandmaHouse", "scene": "res://scenes/world/grandma_house.tscn", "dir": "res://assets/rooms/grandma_house",
		"tileset": "res://scenes/world/grandma_house_tileset.tres", "map": KOHAKU_MAP, "street": Vector2i(18, 30),
		"npcs": [],
		"footprints": {
			"jar_shelf": Rect2i(1, 3, 4, 1), "herb_rack": Rect2i(1, 6, 4, 2), "barrel_left": Rect2i(1, 8, 2, 2), "barrel_right": Rect2i(3, 8, 2, 2),
			"bed": Rect2i(11, 3, 4, 4), "candle_table": Rect2i(9, 9, 2, 2), "stool": Rect2i(11, 10, 1, 1), "sacks": Rect2i(1, 12, 3, 3),
		},
		"talks": {"jar_shelf": "grandma_jars", "herb_rack": "grandma_herbs", "bed": "grandma_bed"},
		"chest": [Vector2i(13, 13), "grandma_chest"],
	},
	{
		"name": "Jeweller", "scene": "res://scenes/world/jeweller.tscn", "dir": "res://assets/rooms/jeweller",
		"tileset": "res://scenes/world/jeweller_tileset.tres", "map": KOHAKU_MAP, "street": Vector2i(46, 13),
		"npcs": [],
		"footprints": {
			"firewood": Rect2i(2, 3, 2, 2), "stove": Rect2i(4, 3, 2, 2), "stove_tools": Rect2i(6, 3, 2, 2), "workbench": Rect2i(1, 6, 3, 6),
			"stool": Rect2i(4, 7, 1, 3), "cabinet": Rect2i(10, 3, 3, 2), "amber_box": Rect2i(11, 13, 2, 2), "sack": Rect2i(13, 13, 2, 2),
		},
		"talks": {"workbench": "jeweller_bench", "cabinet": "jeweller_cabinet", "amber_box": "jeweller_box"},
	},
	{
		"name": "Bunkhouse", "scene": "res://scenes/world/bunkhouse.tscn", "dir": "res://assets/rooms/bunkhouse",
		"tileset": "res://scenes/world/bunkhouse_tileset.tres", "map": KOHAKU_MAP, "street": Vector2i(46, 32),
		"npcs": [],
		"footprints": {
			"stove": Rect2i(5, 3, 2, 2), "toma_bed": Rect2i(11, 3, 4, 2), "patched_bed": Rect2i(13, 6, 2, 5), "grey_bed": Rect2i(1, 6, 3, 4),
			"table": Rect2i(7, 6, 3, 5), "tool_rack": Rect2i(1, 12, 4, 3), "lantern": Rect2i(14, 11, 1, 1),
		},
		"talks": {"toma_bed": "miners_bed", "table": "miners_table", "tool_rack": "miners_rack"},
	},
]


## Dodaje na mapie wioski wejścia do wszystkich jej domów (nazwa przejścia: Exit + nazwa pokoju).
static func add_doors(map: MapBuilder, village: String) -> void:
	for room: Dictionary in ROOMS:
		if room["map"] == village:
			map.add_exit("Exit" + (room["name"] as String), Rect2i((room["street"] as Vector2i) + Vector2i.UP, Vector2i.ONE), room["scene"], ARRIVAL, Vector2i.UP)
