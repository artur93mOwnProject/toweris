extends SceneTree
## Buduje mapę „dom bohatera i okolica” (pierwszy ekran gry): polana w lasku,
## miejsce pod dom i trzy ścieżki do wyjść: do lasu (północ), na skałki (zachód), do wioski (wschód).
## Dom, płotek i przejścia na inne mapy dochodzą w kolejnych krokach.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_home.gd [-- --force]

const SCENE_PATH := "res://scenes/world/home.tscn"
const SIZE := Vector2i(36, 24)
const HOUSE_LOT := Rect2i(14, 7, 8, 6)  # miejsce pod dom z podwórkiem (krok 2)
const HERO_START := Vector2i(17, 13)  # przed drzwiami domu

## Kręte ścieżki przez punkty kontrolne (punkty poza mapą = wyjście za krawędź).
const PATHS := [
	[Vector2i(17, 13), Vector2i(17, 16), Vector2i(12, 18), Vector2i(7, 15), Vector2i(3, 11), Vector2i(-2, 10)],  # na skałki (zachód)
	[Vector2i(17, 16), Vector2i(23, 18), Vector2i(30, 16), Vector2i(37, 17)],  # do wioski (wschód)
	[Vector2i(25, 17), Vector2i(28, 11), Vector2i(25, 5), Vector2i(26, -2)],  # do lasu (północ)
]
const PATH_WIDTH := 3.0
const TREE_CHANCE := 0.45
const DECOR_CHANCE := 0.08


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := MapBuilder.new("Home", SIZE, 7)
	map.fill_grass()
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.paint_paths()
	map.reserve(HOUSE_LOT)
	map.tree_border()
	map.scatter_trees(Rect2i(2, 2, SIZE.x - 4, SIZE.y - 4), TREE_CHANCE, 1)
	map.scatter_decor(DECOR_CHANCE)
	map.add_hero(HERO_START)
	map.save(SCENE_PATH)
	quit()
