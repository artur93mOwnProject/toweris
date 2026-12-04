extends SceneTree
## Buduje mapę lasu prologu (scenes/world/forest_1.tscn) w nowym stylu: gęsty las z kafelków Wang
## i obiektów natury, kręta ścieżka od wyjścia do domu (dół mapy) w głąb lasu i boczne dróżki na polany.
## Fabuła prologu:
## - kłody do porąbania (zadanie mamy), każda z własną flagą `done_flag` (porąbana znika na zawsze),
## - slime'y-strażnicy przy kłodach (stoją w miejscu; dopóki żyją, kłody nie da się porąbać),
## - dwa slime'y krążące przy ścieżce,
## - King Slime ukryty; wyskakuje z zasadzki (Ambush), gdy bohater z drewnem chce wyjść z lasu.
## Las jest ślepą polaną: jedyne wyjście prowadzi do domu.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_forest.gd [-- --force]

const SCENE_PATH := "res://scenes/world/forest_1.tscn"
const SIZE := Vector2i(40, 26)
const SEED := 11

const HOME_MAP := "res://scenes/world/home.tscn"
const HOME_ARRIVAL := Vector2i(26, 1)  # na mapie domu: górna ścieżka (build_home.gd wypisuje tę kratkę)

const SLIME_SCENE := "res://scenes/monsters/slime.tscn"
const KING_SCENE := "res://scenes/monsters/king_slime.tscn"
const LOG_SCENE := "res://scenes/world/objects/fallen_log.tscn"
const GUARDED_DIALOGUE := "res://data/dialogues/log_guarded.tres"
const AMBUSH_SCRIPT := "res://scripts/world/ambush.gd"
const AMBUSH_DIALOGUE := "res://data/dialogues/ambush_king_slime.tres"
const KING_DEFEATED_DIALOGUE := "res://data/dialogues/king_slime_defeated.tres"
const AMBUSH_TRIGGER := "firewood_collected"  # data/quests/firewood.tres: done_flag
const KING_DEFEAT_FLAG := "king_slime_defeated"
## Miejsce King Slime'a, gdy zasadzka nie znajdzie wolnej kratki przy bohaterze: ścieżka przy wyjściu.
const KING_CELL := Vector2i(21, 20)

## Ścieżki przez punkty kontrolne w wierzchołkach siatki (punkt poza mapą = wyjście za krawędź).
const PATHS := [
	[Vector2i(21, 28), Vector2i(21, 21), Vector2i(19, 15), Vector2i(22, 9), Vector2i(20, 6)],  # główna, z dołu w głąb lasu (kończy się na polanie, nad nią las)
	[Vector2i(19, 14), Vector2i(14, 11), Vector2i(10, 10)],  # na polanę z kłodą 1 (zachód)
	[Vector2i(21, 10), Vector2i(26, 8), Vector2i(28, 8)],  # na polanę z kłodą 2 (wschód)
	[Vector2i(21, 20), Vector2i(15, 20), Vector2i(10, 19)],  # na polanę z kłodą 3 (południowy zachód)
]
const PATH_WIDTH := 3.0

## Kłody (kratki) i ich strażnicy: kratka obok kłody, od strony dojścia ścieżką.
const LOG_CELLS: Array[Vector2i] = [Vector2i(7, 9), Vector2i(29, 7), Vector2i(9, 19)]
const GUARD_CELLS: Array[Vector2i] = [Vector2i(8, 9), Vector2i(28, 7), Vector2i(9, 18)]
## Slime'y krążące przy ścieżce.
const WANDER_CELLS: Array[Vector2i] = [Vector2i(20, 16), Vector2i(31, 17)]
## Polany bez drzew: wokół kłód, na końcu ścieżki i przy slime krążącym na wschodzie (drugi krąży po ścieżce).
const CLEARINGS: Array[Rect2i] = [
	Rect2i(4, 7, 7, 5), Rect2i(26, 5, 7, 5), Rect2i(6, 17, 7, 5),
	Rect2i(17, 5, 7, 4), Rect2i(28, 15, 7, 6),
]
const TREE_CHANCE := 0.95
const SHRUB_CHANCE := 0.05
const DECORATION_CHANCE := 0.07


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := WangMapBuilder.new("Forest1", SIZE, SEED)
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.paint_ground()
	for clearing in CLEARINGS:
		map.reserve(clearing)
	_add_logs_and_guards(map)
	map.forest_border()
	map.scatter_nature_trees(Rect2i(2, 2, SIZE.x - 4, SIZE.y - 4), TREE_CHANCE, 0)
	map.seal_border()
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var exit_area := map.edge_area(Vector2i.DOWN)
	var arrival := MapBuilder.arrival_cell(exit_area, Vector2i.DOWN)
	map.add_exit("ExitHome", exit_area, HOME_MAP, HOME_ARRIVAL, Vector2i.DOWN)
	map.report_leaks(arrival, [exit_area] as Array[Rect2i])
	for i in WANDER_CELLS.size():
		map.add_monster(SLIME_SCENE, "SlimeWander%d" % (i + 1), WANDER_CELLS[i])
	_add_king_slime(map)
	map.add_ambience()
	map.add_hero(arrival)
	print("Przybycie z domu: ", arrival, " (wpisz jako FOREST_ARRIVAL w build_home.gd)")
	map.save(SCENE_PATH)
	quit()


func _add_logs_and_guards(map: WangMapBuilder) -> void:
	for i in LOG_CELLS.size():
		# set() zamiast pól: skrypt narzędzia nie zna typów zależnych od autoloadów (Interactable, Monster)
		var log_node: Node2D = map.add_object(LOG_SCENE, LOG_CELLS[i])
		log_node.name = "FallenLog%d" % (i + 1)
		log_node.set("done_flag", "forest_log_%d_chopped" % (i + 1))
		var guard := map.add_monster(SLIME_SCENE, "SlimeGuard%d" % (i + 1), GUARD_CELLS[i])
		guard.set("wander", false)
		guard.set("defeat_flag", "forest_guard_%d_defeated" % (i + 1))
		log_node.set("guard", guard)
		log_node.set("guarded_dialogue", load(GUARDED_DIALOGUE))


func _add_king_slime(map: WangMapBuilder) -> void:
	var king := map.add_monster(KING_SCENE, "KingSlime", KING_CELL)
	king.set("ambush_only", true)
	king.set("defeat_flag", KING_DEFEAT_FLAG)
	king.set("defeat_dialogue", load(KING_DEFEATED_DIALOGUE))
	var ambush := Node.new()
	ambush.name = "KingSlimeAmbush"
	ambush.set_script(load(AMBUSH_SCRIPT))
	ambush.set("monster", king)
	ambush.set("trigger_flag", AMBUSH_TRIGGER)
	ambush.set("dialogue", load(AMBUSH_DIALOGUE))
	map.root.add_child(ambush)
	ambush.owner = map.root
