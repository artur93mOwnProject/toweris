class_name FloorMap
extends Node2D
## Piętro Studni: łączy bohatera z potworami i wyjściem na wyższe piętro.
## Spotkanie otwiera ekran walki; wygrana usuwa potwora z mapy,
## przegrana przenosi bohatera na start piętra z pełnym HP.
## Wejście na kratkę wyjścia (FloorExit) przenosi na kolejne piętro.

signal battle_started(monster: Monster)
signal battle_finished(monster: Monster, won: bool)

const BATTLE_SCENE := preload("res://scenes/battle/battle.tscn")
const HERO_STATS := preload("res://data/battlers/hero.tres")

## Drużyna na start gry (do 4 bohaterów, kolejność = kolumna w walce). Puste = sam bohater.
## Używana tylko na pierwszym piętrze; potem drużyna przechodzi dalej w Game.party.
@export var party_stats: Array[BattlerStats] = []

var in_battle := false
var party: Array[Battler]:
	get:
		return Game.party

var _hero: Hero
var _hero_start := Vector2i.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # działa też, gdy świat jest zapauzowany
	if Game.party.is_empty():
		for stats in (party_stats if not party_stats.is_empty() else [HERO_STATS]):
			Game.party.append(Battler.new(stats))
	for child in get_children():
		if child is Hero or child is Monster:
			child.process_mode = Node.PROCESS_MODE_PAUSABLE
		if child is Hero:
			_hero = child
			child.encountered.connect(_on_encounter)
			child.stepped.connect(_on_hero_stepped)
		elif child is Monster:
			child.encountered.connect(_on_encounter)
	if _hero:
		if Game.spawn_cell != Game.NO_SPAWN:
			_hero.place_at(Game.spawn_cell)
			Game.spawn_cell = Game.NO_SPAWN
		_hero_start = _hero.cell


func _on_hero_stepped(cell: Vector2i) -> void:
	for exit: FloorExit in get_tree().get_nodes_in_group("floor_exits"):
		if exit.cell == cell and exit.target_floor != "":
			Game.change_floor(exit.target_floor, exit.spawn_cell)
			return


func _on_encounter(monster: Monster) -> void:
	if in_battle or Game.changing_floor:
		return
	in_battle = true
	get_tree().paused = true
	battle_started.emit(monster)
	var battle: Battle = BATTLE_SCENE.instantiate()
	add_child(battle)
	var enemies: Array[Battler] = [Battler.new(monster.stats)]
	battle.start(party, enemies)
	var won: bool = await battle.finished
	if won:
		monster.queue_free()
	else:
		for member in party:
			member.heal_full()
		_hero.place_at(_hero_start)
	get_tree().paused = false
	in_battle = false
	battle_finished.emit(monster, won)
