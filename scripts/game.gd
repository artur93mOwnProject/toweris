extends Node
## Autoload „Game”: stan gry, który przeżywa zmianę mapy (drużyna z HP, poziomem, PD i ekwipunkiem,
## plecak, portfel, flagi fabularne) oraz przejście między mapami z wygaszeniem ekranu.

signal flag_set(flag: String)
signal map_entered(map: String, cell: Vector2i, facing: Vector2i)  ## przejście na mapę (nie wczytanie gry): czas na autozapis

const FADE_TIME := 0.35
const NO_SPAWN := Vector2i(-1, -1)
## Zadania zbierania w grze (licznik na ekranie, zakończenie po zebraniu).
const QUESTS: Array[CollectQuest] = [preload("res://data/quests/firewood.tres"), preload("res://data/quests/amber.tres")]
## Towarzysze, którzy mogą dołączyć na stałe (po ustawieniu swojej flagi).
const COMPANIONS: Array[Companion] = [preload("res://data/companions/asebi.tres")]
const HUNTS: Array[HuntQuest] = [preload("res://data/quests/wash_up.tres"), preload("res://data/quests/breakfast.tres"),
	preload("res://data/quests/ask_shopkeeper.tres"), preload("res://data/quests/parcel.tres"),
	preload("res://data/quests/old_boar.tres"), preload("res://data/quests/capital_road.tres"),
	preload("res://data/quests/camp_duel.tres"), preload("res://data/quests/camp_rest.tres"),
	preload("res://data/quests/camp_morning.tres"),
	preload("res://data/quests/exam_queue.tres"), preload("res://data/quests/exam_suzu.tres"),
	preload("res://data/quests/exam_wait.tres"), preload("res://data/quests/exam_sign.tres"),
	preload("res://data/quests/exam_watch.tres"), preload("res://data/quests/exam_bell.tres"),
	preload("res://data/quests/exam_counter.tres"), preload("res://data/quests/exam_hammer.tres"),
	preload("res://data/quests/exam_break.tres"), preload("res://data/quests/exam_archer.tres"),
	preload("res://data/quests/exam_leaves.tres"), preload("res://data/quests/exam_pairs.tres"),
	preload("res://data/quests/exam_sleep.tres"), preload("res://data/quests/exam_gather.tres"),
	preload("res://data/quests/exam_enter.tres"), preload("res://data/quests/exam_maze.tres"),
	preload("res://data/quests/exam_leaf.tres"),
	preload("res://data/quests/miners_lamp.tres"), preload("res://data/quests/bard_song.tres"), preload("res://data/quests/baker_rolls.tres")]

var party: Array[Battler] = []
var spawn_cell := NO_SPAWN  # gdzie postawić bohatera na nowej mapie (NO_SPAWN = miejsce ze sceny)
var spawn_facing := Vector2i.DOWN
var spawn_walk: Array[Vector2i] = []  # kroki bohatera po schodach na nowej mapie (MapExit.arrival_walk)
var spawn_lift: Array[int] = []  # wysokość bohatera na tych krokach (MapExit.arrival_lift)
var spawn_from_save := false  # bohater wraca z zapisu gry: kratkę trzeba sprawdzić (ResumeSpot)
var changing_map := false
var random_battles := true  # wyłącznik losowych walk (menu, System); zostaje w ustawieniach gracza
var world_visits: Array[Vector2i] = []  # po jednej kratce z każdej odkrytej krainy mapy świata
var flags := {}  # flagi fabularne, np. "quest_firewood" (co już się wydarzyło)
var inventory := Inventory.new()  # plecak drużyny
var wallet := Wallet.new()  # złoto drużyny
var bestiary := Bestiary.new()  # odkryte słabości i odporności potworów

var _fade: ColorRect


func _ready() -> void:
	inventory.changed.connect(_share_keepsakes)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)
	if OS.is_debug_build():
		var start := DevStart.from_args(OS.get_cmdline_user_args())
		if start:
			_dev_start.call_deferred(start)


func has_flag(flag: String) -> bool:
	return flags.has(flag)


func set_flag(flag: String) -> void:
	flags[flag] = true
	gather_party()
	flag_set.emit(flag)


## Do drużyny dołączają towarzysze, których flaga jest już ustawiona (PartyRoster), a ich wspólna technika przychodzi z własną flagą.
func gather_party() -> void:
	PartyRoster.gather(party, COMPANIONS, has_flag)
	DuoStrike.teach(party, has_flag)
	_share_keepsakes()


## Premie pamiątek z plecaka (Keepsakes).
func _share_keepsakes() -> void:
	Keepsakes.hand_out(party, inventory)


## Cofa flagę rzeczy, które można przełączać (np. zapalona latarnia); słuchacze odświeżają się tak samo.
func clear_flag(flag: String) -> void:
	flags.erase(flag)
	flag_set.emit(flag)


## Zadania z widocznym licznikiem (przyjęte, jeszcze nie zebrane).
func active_quests() -> Array[CollectQuest]:
	return QUESTS.filter(func(quest: CollectQuest) -> bool: return quest.is_active(has_flag))


## Linie z celami zadań w toku do rogu ekranu: liczniki zbierania, potem polowania.
func quest_lines() -> PackedStringArray:
	var lines := PackedStringArray()
	for quest in active_quests():
		lines.append(tr(quest.counter_text) % [quest.progress(inventory), quest.amount])
	for hunt in HUNTS:
		if hunt.is_active(has_flag):
			lines.append(tr(hunt.goal_text))
	return lines


## Kończy przyjęte zadania, które mają już dość przedmiotów (ustawia ich flagę) i je zwraca,
## żeby mapa mogła pokazać kwestię na zakończenie.
func complete_quests() -> Array[CollectQuest]:
	var completed: Array[CollectQuest] = []
	for quest in active_quests():
		if quest.is_complete(inventory):
			set_flag(quest.done_flag)
			completed.append(quest)
	return completed


## Czy ktoś z drużyny ma założony ten przedmiot.
func is_equipped(item: Item) -> bool:
	return party.any(func(member: Battler) -> bool: return member.equipment.has_item(item))


func change_map(scene_path: String, spawn: Vector2i, facing := Vector2i.DOWN, walk: Array[Vector2i] = [],
		lift: Array[int] = []) -> void:
	if changing_map:
		return
	await _travel(scene_path, spawn, facing, walk, lift)


## Noc na mapie `scene_path`: ekran gaśnie, w ciemności ustawia się `flag` i mapa wczytuje się od nowa, już rano.
func pass_night(scene_path: String, spawn: Vector2i, facing: Vector2i, flag: String) -> void:
	if changing_map:
		return
	await _travel(scene_path, spawn, facing, [], [], true, flag)


## Scena, która nie jest mapą (zakończenie dema): przejście z wygaszeniem, ale bez autozapisu.
func play_scene(scene_path: String) -> void:
	if changing_map:
		return
	await _travel(scene_path, NO_SPAWN, Vector2i.DOWN, [], [], false)


## Stan gry do zapisu; bohater stoi na mapie `map`, na kratce `cell`.
func snapshot(map: String, cell: Vector2i, facing: Vector2i) -> SaveData:
	var data := SaveData.new()
	data.map = map
	data.cell = cell
	data.facing = facing
	data.party = party
	data.inventory = inventory
	data.wallet = wallet
	data.bestiary = bestiary
	data.flags = flags
	data.world_visits = world_visits
	return data


## Nowa gra: czysty stan (ustawienia gracza zostają).
func reset() -> void:
	_take_state(SaveData.new())


## Przegrana walka: wracamy do ostatniego zapisu (ręcznego albo autozapisu), z mniejszym złotem.
## `lesson_xp`: tyle PD drużyna wynosi z przegranej (BossLesson). false = nie ma zapisu i nic się nie stało.
func return_to_last_save(lesson_xp := 0) -> bool:
	var data := SaveService.latest()
	if data == null:
		return false
	DefeatPenalty.apply(data.party, data.wallet)
	BossLesson.teach(data.party, lesson_xp)
	resume(data)
	if lesson_xp > 0:
		SaveService.autosave(data.map, data.cell, data.facing)  # nauczka zostaje też po kolejnej przegranej
	return true


## Wczytana gra: cały stan, potem mapa z zapisu (mapa przy starcie czyta flagi i drużynę).
## Z ekranu tytułowego albo po przegranej: stara mapa trzyma odwołania do starego stanu, więc od razu znika.
func resume(data: SaveData) -> void:
	if changing_map:
		return
	_take_state(data)
	spawn_from_save = true
	await _travel(data.map, data.cell, data.facing, [], [], false)


func _take_state(data: SaveData) -> void:
	party = data.party
	inventory = data.inventory
	wallet = data.wallet
	bestiary = data.bestiary
	flags = data.flags
	world_visits = data.world_visits
	inventory.changed.connect(_share_keepsakes)
	_share_keepsakes()


func _travel(scene_path: String, spawn: Vector2i, facing: Vector2i, walk: Array[Vector2i], lift: Array[int],
		announce := true, flag_in_the_dark := "") -> void:
	changing_map = true
	get_tree().paused = true
	await _fade_to(1.0)
	if not flag_in_the_dark.is_empty():
		set_flag(flag_in_the_dark)
	spawn_cell = spawn
	spawn_facing = facing
	spawn_walk = walk
	spawn_lift = lift
	get_tree().change_scene_to_file(scene_path)
	await get_tree().scene_changed
	if announce:
		map_entered.emit(scene_path, spawn, facing)
	get_tree().paused = false
	await _fade_to(0.0)
	changing_map = false


## Start od środka fabuły (`-- --boss`, tylko wersja deweloperska): flagi i plecak, mapa, potem bohater.
func _dev_start(start: DevStart) -> void:
	start.apply_story(set_flag, inventory)
	wallet.add(start.gold)
	await _travel(start.map, start.spawn, start.facing, [], [], false)
	start.apply_party(party, inventory, DevStart.level_from_args(OS.get_cmdline_user_args()))
	map_entered.emit(start.map, start.spawn, start.facing)
	var map := get_tree().current_scene as FloorMap
	if map and not start.monsters.is_empty():
		map.ambush(start.monsters)


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, FADE_TIME)
	await tween.finished
