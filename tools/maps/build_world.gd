extends SceneTree
## Buduje mapę świata, region 1 (scenes/world/world.tscn): miniatury jak w JRPG. Wioska Erabara (wejście
## od dołu), droga na południe do miasteczka (zamknięta do etapu 4), jezioro, góry i lasy, a na północy
## Hanataka (tylko widok). Kroki mogą zacząć losową walkę (data/encounters/region_1.tres).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_world.gd [-- --force]

const SCENE_PATH := "res://scenes/world/world.tscn"
const SIZE := Vector2i(48, 36)  ## parzyste: brzeg z ikon 2×2
const ENCOUNTERS := "res://data/encounters/region_1.tres"
const VILLAGE_SCENE := "res://scenes/world/objects/world/village.tscn"
const HANATAKA_SCENE := "res://scenes/world/objects/world/hanataka.tscn"
const VILLAGE_MAP := "res://scenes/world/village.tscn"
const VILLAGE_ARRIVAL := Vector2i(37, 1)  # północny brzeg wioski (build_village.gd wypisuje tę kratkę)
const LOCKED_ROAD := "res://data/dialogues/locked_road.tres"

const VILLAGE_DOOR := Vector2i(18, 12)
const HANATAKA := Vector2i(37, 11)
const START := VILLAGE_DOOR + Vector2i.DOWN
const HERO_OFFSET := Vector2(0, -4)  ## stopy małego bohatera (płótno 24–28 px)
const HERO_SHADOW := Vector2i(12, 4)

const DOOR_WALKWAY := Rect2i(18, 13, 2, 4)  ## droga spod wejścia do wioski (wyśrodkowana na kolumnie)
const SOUTH_ROAD := Rect2i(27, 29, 1, 8)  ## 2 kratki, na parzystej kolumnie: pasuje do ikon brzegu
const PATHS := [
	[Vector2i(19, 16), Vector2i(21, 21), Vector2i(27, 24), Vector2i(27, 30)],  # droga na południe
	[Vector2i(27, 24), Vector2i(32, 25)],  # nad jezioro
	[Vector2i(27, 24), Vector2i(30, 18), Vector2i(36, 14)],  # pod Hanatakę
]
const PATH_WIDTH := 2.0
const LAKE_CENTER := Vector2i(38, 25)
const LAKE_RADIUS := Vector2i(6, 4)
## Kępy: [ikona, obszar, gęstość, odstęp w kratkach]
const CLUSTERS := [
	["crags", Rect2i(2, 14, 8, 14), 0.75],
	["crags", Rect2i(20, 2, 12, 6), 0.7],
	["forest", Rect2i(2, 2, 12, 8), 0.8],
	["forest", Rect2i(8, 24, 14, 10), 0.6],
	["forest", Rect2i(30, 30, 16, 4), 0.7],
	["forest", Rect2i(2, 2, 44, 32), 0.08, 1],
]


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := WorldMapBuilder.new("World", SIZE, 21)
	map.add_walkway(DOOR_WALKWAY)
	map.add_walkway(SOUTH_ROAD)
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.add_pond(LAKE_CENTER, LAKE_RADIUS)
	map.paint_ground()
	map.add_object(VILLAGE_SCENE, VILLAGE_DOOR)
	map.add_object(HANATAKA_SCENE, HANATAKA)
	map.reserve(Rect2i(VILLAGE_DOOR + Vector2i(-2, -3), Vector2i(5, 6)))
	map.reserve(Rect2i(32, 3, 10, 11))  # wokół Hanataki
	map.icon_border("forest")
	for cluster: Array in CLUSTERS:
		map.icon_cluster(cluster[0], cluster[1], cluster[2], cluster[3] if cluster.size() > 3 else 0)
	var south := map.edge_area(Vector2i.DOWN)
	var door := Rect2i(VILLAGE_DOOR, Vector2i.ONE)
	map.add_exit("ExitVillage", door, VILLAGE_MAP, VILLAGE_ARRIVAL, Vector2i.DOWN)
	map.add_exit("ExitRoad", south, "", Vector2i.ZERO, Vector2i.DOWN, LOCKED_ROAD)
	map.report_leaks(START, [south] as Array[Rect2i])
	print("Przybycie z wioski: ", START, "; droga na południe: ", south)
	map.add_encounters(ENCOUNTERS)
	map.add_ambience()
	map.add_mini_hero(START, HERO_OFFSET, HERO_SHADOW)
	map.save(SCENE_PATH)
	quit()
