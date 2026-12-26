extends SceneTree
## Buduje sztolnię bursztynu (scenes/world/hollow.tscn) w korzeniu za Kohaku: wejście od południa, pętla
## czterech komór i źródło strumienia na północy, przy którym żeruje Stary Odyniec.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hollow.gd [-- --force]

const SCENE_PATH := "res://scenes/world/hollow.tscn"
const WATER_MASK := "res://data/water/hollow_water.res"
const SIZE := Vector2i(64, 48)
const SEED := 23
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 6
const YARD := "res://scenes/world/mine_yard.tscn"
const YARD_ARRIVAL := Vector2i(23, 10)  ## pod wejściem do sztolni (build_mine_yard.gd wypisuje tę kratkę)
const ENTRANCE_X := 32

const ROOMS := [
	[Vector2(32, 37), Vector2(11, 5.5)],  # wejście
	[Vector2(12, 29), Vector2(9.5, 6)],  # nietoperze
	[Vector2(13, 11), Vector2(10, 6)],  # pniaki
	[Vector2(52, 29), Vector2(9.5, 6)],  # chrząszcze
	[Vector2(45, 11), Vector2(14, 8)],  # źródło
]
const TUNNELS := [
	[Vector2i(32, 37), Vector2i(32, 54)],
	[Vector2i(32, 37), Vector2i(20, 33), Vector2i(12, 29)],
	[Vector2i(12, 29), Vector2i(10, 20), Vector2i(13, 11)],
	[Vector2i(13, 11), Vector2i(26, 13), Vector2i(36, 12)],
	[Vector2i(32, 37), Vector2i(44, 34), Vector2i(52, 29)],
	[Vector2i(52, 29), Vector2i(54, 21), Vector2i(48, 13)],
]
const TUNNEL_WIDTH := 6.0
const TRAIL_WIDTH := 2.0
const POOL := [[Vector2(45, 8), Vector2(4, 2)], [Vector2(49, 7), Vector2(3, 1.8)]]

const OBJ := "res://scenes/world/objects/"
const VEIN := OBJ + "hollow/amber_vein.tscn"
const VEIN_EMPTY := OBJ + "hollow/amber_vein_empty.tscn"
const SHROOM := OBJ + "hollow/glow_shroom.tscn"
const GLOW := OBJ + "hollow/lantern_glow.tscn"
const AMBIENCE := "res://scenes/world/ambience/hollow_ambience.tscn"
## [kratka, flaga wydobycia, nazwa strażnika (pusta = nikt nie pilnuje)]
const VEINS := [
	[Vector2i(6, 27), "amber_vein_1", ""],
	[Vector2i(8, 8), "amber_vein_2", "StumpGuard"],
	[Vector2i(57, 27), "amber_vein_3", "BeetleGuard"],
]
const GUARDED := "res://data/dialogues/amber_guarded.tres"
const LANTERNS: Array[Vector2i] = [Vector2i(28, 39), Vector2i(36, 39), Vector2i(18, 28), Vector2i(46, 28), Vector2i(19, 9)]
const PROPS := [["mine/amber_crates", Vector2i(25, 38)], ["woodpile", Vector2i(39, 38)],
		["village/bench", Vector2i(33, 34)], ["mine/cart_spilled", Vector2i(15, 26)], ["mine/tool_rack", Vector2i(15, 8)]]
## [scena, nazwa, kratka, towarzysze]
const MONSTERS := [
	["bat", "Bat", Vector2i(14, 31), []],
	["bat", "BatPair", Vector2i(38, 11), ["bat"]],
	["stump", "StumpGuard", Vector2i(10, 9), []],
	["stump", "StumpBat", Vector2i(26, 13), ["bat"]],
	["beetle", "BeetleGuard", Vector2i(55, 28), []],
	["beetle", "BeetleBat", Vector2i(49, 31), ["bat"]],
	["wolf", "WolfPair", Vector2i(53, 20), ["wolf"]],
	["old_boar", "OldBoar", Vector2i(46, 13), []],
]
const SHROOM_CHANCE := 0.04


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HollowMapBuilder.new("Hollow", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.carve(ROOMS, TUNNELS, TUNNEL_WIDTH, noise)
	for points: Array in TUNNELS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, TRAIL_WIDTH)
	map.settle_paths()
	map.add_pool(map.blobs(POOL, noise, 0.1))
	map.paint_ground()
	var south := map.open_edge(Vector2i.DOWN)
	var start := MapBuilder.arrival_cell(south, Vector2i.DOWN)
	map.add_exit("ExitYard", south, YARD, YARD_ARRIVAL, Vector2i.DOWN)
	for cell in LANTERNS:
		map.add_checked(OBJ + "village/lantern.tscn", cell)
		map.add_bridge_sprite_at(GLOW, cell)
	for prop: Array in PROPS:
		map.add_checked(OBJ + (prop[0] as String) + ".tscn", prop[1])
	var guards := _add_monsters(map)
	_add_veins(map, guards)
	map.scatter(SHROOM, SHROOM_CHANCE)
	print("Przybycie z placu: ", start, "; wyjście: ", south)
	map.report_leaks(start, [south] as Array[Rect2i])
	var ambience: Node = (load(AMBIENCE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	map.root.add_child(ambience)
	ambience.owner = map.root
	CavePainting.dress(map, "hollow", WATER_MASK)
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


func _add_monsters(map: HollowMapBuilder) -> Dictionary:
	var added := {}
	for entry: Array in MONSTERS:
		var monster := map.add_monster("res://scenes/monsters/%s.tscn" % entry[0], entry[1], entry[2])
		var friends: Array[PackedScene] = []
		for friend: String in entry[3]:
			friends.append(load("res://scenes/monsters/%s.tscn" % friend))
		monster.set("companions", friends)
		added[entry[1]] = monster
		map.reserve(Rect2i(entry[2], Vector2i.ONE))
	return added


func _add_veins(map: HollowMapBuilder, guards: Dictionary) -> void:
	for entry: Array in VEINS:
		map.add_bridge_sprite_at(VEIN_EMPTY, entry[0])
		map.add_checked(VEIN, entry[0])
		var vein := map.root.get_child(map.root.get_child_count() - 1)
		vein.set("done_flag", entry[1])
		if guards.has(entry[2]):
			var guard: Node2D = guards[entry[2]]
			guard.set("wander", false)
			guard.set("defeat_flag", (entry[1] as String) + "_guard_defeated")
			vein.set("guard", guard)
			vein.set("guarded_dialogue", load(GUARDED))
