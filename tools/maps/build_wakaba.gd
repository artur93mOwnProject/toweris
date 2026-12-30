extends SceneTree
## Buduje stolicę Wakaba (scenes/world/wakaba.tscn), miasto u stóp Hanataki: na północy pień drzewa, przed nim budynek
## Gildii i brukowany plac z kolejką na egzamin, dookoła ulice z domami; południowe kamienice wystają zza brzegu mapy.
## Wyjścia: drzwi Gildii = sala (build_guild.gd), zachód = droga do obozu (zamknięta: obóz nadal kończy demo).
## Scenka stolicy z końca dema (build_capital.gd) to osobna scena; stąd tylko bruk i kandydaci.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_wakaba.gd [-- --force], potem
## python3 tools/art/paint_places.py wakaba, --import i jeszcze raz generator (PlacePainting).

const SCENE_PATH := "res://scenes/world/wakaba.tscn"
const TILESET := "res://scenes/world/wakaba_tileset.tres"
const PAVING := "res://assets/tiles/grass_paving.png"
const SIZE := Vector2i(68, 48)
const SEED := 53
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8
const VILLAGE := "res://scenes/world/objects/village/"
const OBJ := "res://scenes/world/objects/wakaba/"

const GUILD_MAP := "res://scenes/world/guild.tscn"
const GUILD_ARRIVAL := Vector2i(11, 14)  ## tuż za drzwiami (build_guild.gd)
const CAMP_MAP := "res://scenes/world/camp.tscn"
const CAMP_ARRIVAL := Vector2i(38, 16)  ## przy wschodnim brzegu obozu (build_camp.gd wypisuje tę kratkę)
const LOCKED_ROAD := "res://data/dialogues/locked_wakaba_road.tres"
const LOCKED_HOUSE := "res://data/dialogues/locked_wakaba_house.tres"
const LOCKED_SHOP := "res://data/dialogues/locked_wakaba_shop.tres"

## Pień Hanataki: [środek, półosie]; na boki rozchodzą się korzenie.
const TRUNK := [[Vector2(34, -4), Vector2(24, 10)], [Vector2(8, -3), Vector2(16, 7)], [Vector2(60, -3), Vector2(16, 7)]]
## Kora pnia biegnie w górę, a korzeni na boki: [punkty, szerokość na początku, na końcu].
const TRUNK_AXES := [[[Vector2(34, 12), Vector2(34, 2), Vector2(34, -20)], 44.0, 40.0],
	[[Vector2(18, -6), Vector2(8, -1), Vector2(-8, 3)], 14.0, 10.0], [[Vector2(50, -6), Vector2(60, -1), Vector2(76, 3)], 14.0, 10.0]]
const GUILD := Vector2i(34, 17)  ## kratka drzwi
const PLAZA_CENTER := Vector2i(35, 25)
const PLAZA_RADIUS := Vector2i(15, 6)
const STREETS := [
	[Vector2i(-2, 25), Vector2i(10, 25), Vector2i(22, 25)],  # od obozu na plac
	[Vector2i(48, 25), Vector2i(56, 25), Vector2i(62, 25)],
	[Vector2i(35, 30), Vector2i(35, 40)],
	[Vector2i(7, 40), Vector2i(20, 40), Vector2i(35, 40), Vector2i(48, 40), Vector2i(62, 40)],
	[Vector2i(13, 26), Vector2i(13, 40)], [Vector2i(56, 26), Vector2i(56, 40)],  # przecznice
]
const STREET_WIDTH := 3.0
## Domy: [scena, kratka drzwi]; drzwi czekają na wnętrza, na razie są zamknięte kwestią bohatera.
const HOUSES := [
	["wakaba_house_red", Vector2i(7, 21)], ["wakaba_house_stone", Vector2i(17, 21)],
	["wakaba_house_jeweller", Vector2i(53, 21)], ["wakaba_house_ochre", Vector2i(61, 21)],
	["wakaba_house_miners", Vector2i(7, 37)], ["wakaba_shop", Vector2i(23, 37)],
	["wakaba_house_wood", Vector2i(46, 37)], ["wakaba_house_stone", Vector2i(61, 37)],
]
## Kamienice za południowym brzegiem mapy: widać tylko dachy, więc nie ma drzwi, do których nie da się dojść.
const ROOFS := [
	["wakaba_house_jeweller", Vector2i(5, 50)], ["wakaba_house_ochre", Vector2i(13, 50)], ["wakaba_house_red", Vector2i(21, 50)],
	["wakaba_house_wood", Vector2i(29, 50)], ["wakaba_house_miners", Vector2i(38, 50)], ["wakaba_house_red", Vector2i(47, 50)],
	["wakaba_house_stone", Vector2i(55, 50)], ["wakaba_house_jeweller", Vector2i(63, 50)],
]
const DOOR_LANE := 5  ## długość dróżki od drzwi do ulicy (wierzchołki)
const PROPS := [
	[OBJ + "exam_board", Vector2i(30, 19)],
	[OBJ + "guild_banner", Vector2i(32, 18)], [OBJ + "guild_banner", Vector2i(36, 18)],
	[VILLAGE + "market_stall", Vector2i(23, 21)], [VILLAGE + "amber_stall", Vector2i(46, 21)],
	[VILLAGE + "well", Vector2i(25, 29)],
	[VILLAGE + "flower_bed", Vector2i(30, 25)], [VILLAGE + "flower_bed", Vector2i(30, 33)], [VILLAGE + "flower_bed", Vector2i(40, 33)],
	[VILLAGE + "bench", Vector2i(28, 30)], [VILLAGE + "bench", Vector2i(20, 28)], [VILLAGE + "bench", Vector2i(51, 28)],
	[VILLAGE + "lantern", Vector2i(21, 22)], [VILLAGE + "lantern", Vector2i(49, 22)], [VILLAGE + "lantern", Vector2i(32, 36)],
	[VILLAGE + "lantern", Vector2i(16, 28)], [VILLAGE + "lantern", Vector2i(53, 38)], [VILLAGE + "lantern", Vector2i(17, 38)],
	[VILLAGE + "barrels", Vector2i(28, 37)], [VILLAGE + "hay_cart", Vector2i(51, 33)], [VILLAGE + "garden_plot", Vector2i(26, 44)],
	[VILLAGE + "fence", Vector2i(3, 28)],
]
## Kolejka na egzamin schodzi od drzwi przez plac i skręca na wschód; koniec (QUEUE_END) czeka na fabułę.
const QUEUE_END := Vector2i(47, 28)
const PEOPLE := [
	["wakaba_warden", [Vector2i(38, 18)], [Vector2i.DOWN, Vector2i.LEFT, Vector2i.DOWN], "", ""],
	["wakaba_archer", [Vector2i(35, 20)], [Vector2i.UP, Vector2i.UP, Vector2i.DOWN], "", ""],
	["wakaba_axeman", [Vector2i(35, 23)], [Vector2i.UP], "", ""],
	["wakaba_sash", [Vector2i(35, 26)], [Vector2i.UP, Vector2i.UP, Vector2i.RIGHT], "", ""],
	["wakaba_miners_child", [Vector2i(36, 29)], [Vector2i.UP, Vector2i.LEFT, Vector2i.UP], "", ""],
	["wakaba_lutist", [Vector2i(39, 28)], [Vector2i.LEFT, Vector2i.DOWN, Vector2i.LEFT], "", ""],
	["wakaba_nervous", [Vector2i(42, 28)], [Vector2i.LEFT, Vector2i.RIGHT], "", ""],
	["wakaba_moss_hood", [Vector2i(45, 27)], [Vector2i.LEFT, Vector2i.LEFT, Vector2i.UP], "", ""],
	["wakaba_vendor", [Vector2i(26, 21)], [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.DOWN], "", ""],  # przy swoim straganie
	["wakaba_merchant", [Vector2i(43, 21)], [Vector2i.DOWN, Vector2i.LEFT, Vector2i.DOWN], "", ""],
	["wakaba_elder", [Vector2i(18, 28)], [Vector2i.UP, Vector2i.RIGHT], "", ""],  # przy ławce, patrzy na przybyszów
	["wakaba_reader", [Vector2i(29, 20)], [Vector2i.UP, Vector2i.UP, Vector2i.RIGHT], "", ""],
	["wakaba_gardener", [Vector2i(28, 43)], [Vector2i.LEFT, Vector2i.LEFT, Vector2i.UP], "", ""],  # przy swoich grządkach
	["wakaba_neighbour", [Vector2i(59, 28)], [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN], "", ""],
	["wakaba_seamstress", [Vector2i(9, 24)], [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.LEFT], "", ""],
	["wakaba_cook", [Vector2i(43, 38)], [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.DOWN], "", ""],
	["wakaba_mason", [Vector2i(52, 25)], [Vector2i.LEFT, Vector2i.DOWN, Vector2i.LEFT], "", ""],  # pilnuje swojego bruku
	["wakaba_cat", [Vector2i(49, 34)], [Vector2i.RIGHT, Vector2i.DOWN], "", ""],
	["wakaba_green_dress", [Vector2i(27, 28), Vector2i(33, 27), Vector2i(41, 30)], [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP], "", ""],  # woda ze studni do kolejki
	["wakaba_porter", [Vector2i(27, 38), Vector2i(34, 36), Vector2i(33, 20)], [Vector2i.RIGHT, Vector2i.UP, Vector2i.UP], "", ""],  # ławki ze składu do Gildii
	["wakaba_girl", [Vector2i(12, 30), Vector2i(14, 38), Vector2i(20, 40), Vector2i(12, 40)], [], "", ""],
	["wakaba_kid", [Vector2i(12, 40), Vector2i(12, 30), Vector2i(14, 38), Vector2i(20, 40)], [], "", ""],  # goni ją po tej samej pętli
]
const WOODS := [
	[Vector2(3, 11), Vector2(4, 3)], [Vector2(13, 10), Vector2(4, 2.6)], [Vector2(65, 11), Vector2(4, 3)], [Vector2(56, 9), Vector2(4, 2.4)],
	[Vector2(1, 32), Vector2(2.4, 4)], [Vector2(67, 30), Vector2(2.6, 6)], [Vector2(24, 11), Vector2(3, 2)], [Vector2(45, 11), Vector2(3, 2)],
	[Vector2(1, 45), Vector2(2, 3)], [Vector2(67, 45), Vector2(2, 3)],
]
const ROOF_ROWS := 9  ## tyle rzędów nad drzwiami zasłania dom
const SHRUB_CHANCE := 0.03
const DECORATION_CHANCE := 0.1


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	_save_tileset()
	var map := HillMapBuilder.new("Wakaba", SIZE, SEED)
	for layer: TileMapLayer in [map.ground, map.decor, map.obstacles]:
		layer.tile_set = load(TILESET)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	map.add_terrain("root", map.blobs(TRUNK, noise))
	_add_streets(map)
	map.paint_ground()
	PlacePainting.dress(map, "wakaba", TRUNK_AXES)
	_add_buildings(map)
	for prop: Array in PROPS:
		_add_in_view(map, prop[0], prop[1])
	for person: Array in PEOPLE:
		map.add_person(person)
	map.reserve(Rect2i(QUEUE_END - Vector2i.ONE, Vector2i.ONE * 3))
	var west := map.edge_area(Vector2i.LEFT)
	map.add_exit("ExitGuild", Rect2i(GUILD, Vector2i.ONE), GUILD_MAP, GUILD_ARRIVAL, Vector2i.UP)
	map.add_exit("ExitCamp", west, CAMP_MAP, CAMP_ARRIVAL, Vector2i.LEFT, LOCKED_ROAD)
	map.fill_thicket(map.blobs(WOODS, noise))
	map.seal_border(1)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var start := MapBuilder.arrival_cell(west, Vector2i.LEFT)
	map.report_leaks(start, [west] as Array[Rect2i])
	print("Przybycie z obozu: ", start, "; pod Gildią: ", GUILD + Vector2i.DOWN, "; koniec kolejki: ", QUEUE_END)
	map.add_ambience(true)
	map.add_hero(start)
	map.save(SCENE_PATH)
	quit()


## Kafelki plenerów z brukiem zamiast ziemi na drogach.
func _save_tileset() -> void:
	var tileset: TileSet = (load(HillMapBuilder.HILL_TILESET) as TileSet).duplicate(true)
	(tileset.get_source(WangMapBuilder.WANG_SOURCE) as TileSetAtlasSource).texture = load(PAVING)
	var err := ResourceSaver.save(tileset, TILESET)
	assert(err == OK, "Nie zapisano kafelków Wakaby")
	tileset.take_over_path(TILESET)


func _add_streets(map: HillMapBuilder) -> void:
	for points: Array in STREETS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, STREET_WIDTH)
	map.add_plaza(PLAZA_CENTER, PLAZA_RADIUS)
	map.add_walkway(Rect2i(GUILD + Vector2i.DOWN - Vector2i(3, 0), Vector2i(8, DOOR_LANE)))
	for house: Array in HOUSES:
		map.add_walkway(Rect2i((house[1] as Vector2i) + Vector2i.DOWN, Vector2i(2, DOOR_LANE)))
	map.settle_paths()


func _add_buildings(map: HillMapBuilder) -> void:
	_add_in_view(map, OBJ + "guild_hall", GUILD)
	map.reserve(Rect2i(GUILD - Vector2i(7, ROOF_ROWS), Vector2i(15, ROOF_ROWS)))
	for i in HOUSES.size():
		var scene: String = HOUSES[i][0]
		var door: Vector2i = HOUSES[i][1]
		_add_in_view(map, OBJ + scene, door)
		map.reserve(Rect2i(door - Vector2i(3, ROOF_ROWS), Vector2i(7, ROOF_ROWS)))
		map.add_exit("DoorHouse%d" % (i + 1), Rect2i(door, Vector2i.ONE), "", Vector2i.ZERO, Vector2i.DOWN,
				LOCKED_SHOP if scene.ends_with("shop") else LOCKED_HOUSE)
	for roof: Array in ROOFS:
		map.add_object(OBJ + (roof[0] as String) + ".tscn", roof[1])


## Obiekt, którego drzewa posadzone później nie zasłonią.
func _add_in_view(map: HillMapBuilder, scene: String, cell: Vector2i) -> void:
	map.keep_in_view(map.add_object(scene + ".tscn", cell).covered_cells())
	map.keep_in_view([cell, cell + Vector2i.DOWN] as Array[Vector2i])
