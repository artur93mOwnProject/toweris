extends SceneTree
## Buduje mapę lasu prologu (scenes/world/forest_1.tscn): kręta ścieżka od wyjścia do domu (dół mapy) w głąb
## gęstego lasu i boczne dróżki na nieregularne polany w słońcu; w górnych rogach piętrowe góry zamykają las.
## Pierwszy kadr po przyjściu z domu pokazuje kratki ok. 6–36 × 9–25, więc kępy drzew wchodzą między ścieżki.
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
const NOISE_FREQUENCY := 0.16
const OVERSCAN := 8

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
## Kępy lasu: [środek, półosie]. Drzewa rosną gęsto, polany to miejsca między kępami.
const WOODS := [
	[Vector2(20, 1), Vector2(10, 3.4)], [Vector2(12, 5), Vector2(4, 2.4)], [Vector2(25, 3), Vector2(3, 2.4)],  # północ
	[Vector2(14, 15.5), Vector2(4.5, 2.6)],  # między ścieżkami do kłód 1 i 3
	[Vector2(26, 13.5), Vector2(3.6, 3.2)], [Vector2(25, 16.5), Vector2(2, 2)],  # na wschód od głównej ścieżki
	[Vector2(1, 14), Vector2(3, 6)], [Vector2(2, 23.5), Vector2(5, 3.4)], [Vector2(13, 25), Vector2(6, 2.6)],  # zachód i południe
	[Vector2(28, 23.5), Vector2(5, 2.8)], [Vector2(35, 24.5), Vector2(6, 3.4)],
	[Vector2(39, 18), Vector2(3, 7)], [Vector2(35.5, 11), Vector2(4, 2)],  # wschód
]
## Piętra gór od najniższego, każde z kęp jak wyżej
const HILLS := [
	[[Vector2(3, 0), Vector2(8, 3.6)], [Vector2(0, 3), Vector2(3, 3)], [Vector2(38, 1), Vector2(5, 6)], [Vector2(35, -1), Vector2(5, 4)]],
	[[Vector2(1, -2), Vector2(6, 4)], [Vector2(39, -2), Vector2(4, 5)]],
]
## Bez pni: kłody z miejscem pod nimi (korony zasłoniłyby kłodę i strażnika), miejsce,
## gdzie spada King Slime, i polana slime'a krążącego na wschodzie.
const OPEN_AREAS: Array[Rect2i] = [
	Rect2i(5, 8, 6, 6), Rect2i(26, 6, 6, 6), Rect2i(7, 17, 6, 7), Rect2i(17, 18, 8, 6),
	Rect2i(28, 14, 7, 9),
]
const LOG_ROOM := Vector2i.ONE  ## tyle kratek wokół kłody bez krzaków i kwiatków
const BOULDER_SCENE := "res://scenes/world/objects/world/boulder.tscn"
const BOULDERS: Array[Vector2i] = [Vector2i(32, 13), Vector2i(5, 17), Vector2i(16, 7)]
const VINES := 0.2  ## szansa na pnącze na kratce ściany
const PLANTS := 0.25  ## szansa na roślinę na kratce półki
const SHRUB_CHANCE := 0.06
const DECORATION_CHANCE := 0.12


func _initialize() -> void:
	if FileAccess.file_exists(SCENE_PATH) and not "--force" in OS.get_cmdline_user_args():
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	var map := HillMapBuilder.new("Forest1", SIZE, SEED)
	map.overscan = OVERSCAN
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = NOISE_FREQUENCY
	for points: Array in PATHS:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		map.add_path(typed, PATH_WIDTH)
	map.settle_paths()
	for area in OPEN_AREAS:
		map.keep_clear(area)
	map.add_hills(map.tiers(HILLS, noise))
	map.paint_ground()
	_add_logs_and_guards(map)
	for cell in BOULDERS:
		map.add_checked(BOULDER_SCENE, cell)
	map.plant_south_edge()  # przed gęstwiną, bo jej podszyt zająłby miejsce i został prosty żywopłot
	map.fill_thicket(_woods(map, noise))
	map.seal_border(1)
	map.hang_vines(VINES)
	PlacePainting.dress(map, "forest_1")
	map.plant_shelves(PLANTS)
	map.scatter_shrubs(SHRUB_CHANCE)
	map.scatter_decorations(DECORATION_CHANCE)
	var exit_area := map.edge_area(Vector2i.DOWN)
	var arrival := MapBuilder.arrival_cell(exit_area, Vector2i.DOWN)
	map.add_exit("ExitHome", exit_area, HOME_MAP, HOME_ARRIVAL, Vector2i.DOWN)
	map.report_leaks(arrival, [exit_area] as Array[Rect2i])
	for i in WANDER_CELLS.size():
		map.add_monster(SLIME_SCENE, "SlimeWander%d" % (i + 1), WANDER_CELLS[i])
	_add_king_slime(map)
	map.add_ambience(true)
	map.add_hero(arrival)
	print("Przybycie z domu: ", arrival, " (wpisz jako FOREST_ARRIVAL w build_home.gd)")
	map.save(SCENE_PATH)
	quit()


## Kratki pni: kępy bez OPEN_AREAS. Pień ma 3×2 kratki (w bok i w górę od swojej), stąd zapas wokół polany.
func _woods(map: HillMapBuilder, noise: FastNoiseLite) -> Dictionary:
	var cells := map.blobs(WOODS, noise)
	for area in OPEN_AREAS:
		for y in range(area.position.y, area.end.y + 1):
			for x in range(area.position.x - 1, area.end.x + 1):
				cells.erase(Vector2i(x, y))
	return cells


func _add_logs_and_guards(map: HillMapBuilder) -> void:
	for i in LOG_CELLS.size():
		# set() zamiast pól: skrypt narzędzia nie zna typów zależnych od autoloadów (Interactable, Monster)
		var log_node: Node2D = map.add_object(LOG_SCENE, LOG_CELLS[i])
		map.reserve(Rect2i(LOG_CELLS[i] - LOG_ROOM, LOG_ROOM * 2 + Vector2i.ONE))
		log_node.name = "FallenLog%d" % (i + 1)
		log_node.set("done_flag", "forest_log_%d_chopped" % (i + 1))
		var guard := map.add_monster(SLIME_SCENE, "SlimeGuard%d" % (i + 1), GUARD_CELLS[i])
		guard.set("wander", false)
		guard.set("defeat_flag", "forest_guard_%d_defeated" % (i + 1))
		log_node.set("guard", guard)
		log_node.set("guarded_dialogue", load(GUARDED_DIALOGUE))


func _add_king_slime(map: HillMapBuilder) -> void:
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
