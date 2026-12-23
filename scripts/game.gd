extends Node
## Autoload „Game”: stan gry, który przeżywa zmianę mapy (drużyna z HP, poziomem, PD i ekwipunkiem,
## plecak, portfel, flagi fabularne) oraz przejście między mapami z wygaszeniem ekranu.

signal flag_set(flag: String)

const FADE_TIME := 0.35
const NO_SPAWN := Vector2i(-1, -1)
## Zadania zbierania w grze (licznik na ekranie, zakończenie po zebraniu).
const QUESTS: Array[CollectQuest] = [preload("res://data/quests/firewood.tres")]

var party: Array[Battler] = []
var spawn_cell := NO_SPAWN  # gdzie postawić bohatera na nowej mapie (NO_SPAWN = miejsce ze sceny)
var spawn_facing := Vector2i.DOWN
var spawn_walk: Array[Vector2i] = []  # kroki bohatera po schodach na nowej mapie (MapExit.arrival_walk)
var spawn_lift: Array[int] = []  # wysokość bohatera na tych krokach (MapExit.arrival_lift)
var changing_map := false
var random_battles := true  # wyłącznik losowych walk (menu, System); do zamknięcia gry
var world_visits: Array[Vector2i] = []  # po jednej kratce z każdej odkrytej krainy mapy świata
var flags := {}  # flagi fabularne, np. "quest_firewood" (co już się wydarzyło)
var inventory := Inventory.new()  # plecak drużyny
var wallet := Wallet.new()  # złoto drużyny
var bestiary := Bestiary.new()  # odkryte słabości i odporności potworów

var _fade: ColorRect


func _ready() -> void:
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
	flag_set.emit(flag)


## Zadania z widocznym licznikiem (przyjęte, jeszcze nie zebrane).
func active_quests() -> Array[CollectQuest]:
	return QUESTS.filter(func(quest: CollectQuest) -> bool: return quest.is_active(has_flag))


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
	changing_map = true
	get_tree().paused = true
	await _fade_to(1.0)
	spawn_cell = spawn
	spawn_facing = facing
	spawn_walk = walk
	spawn_lift = lift
	get_tree().change_scene_to_file(scene_path)
	await get_tree().scene_changed
	get_tree().paused = false
	await _fade_to(0.0)
	changing_map = false


## Start od środka fabuły (`-- --boss`, tylko wersja deweloperska): flagi i plecak, mapa, potem bohater.
func _dev_start(start: DevStart) -> void:
	start.apply_story(set_flag, inventory)
	wallet.add(start.gold)
	await change_map(start.map, start.spawn, start.facing)
	start.apply_party(party, inventory)


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, FADE_TIME)
	await tween.finished
