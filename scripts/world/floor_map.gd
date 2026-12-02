class_name FloorMap
extends Node2D
## Piętro Studni: łączy bohatera z potworami i obsługuje spotkania.
## Spotkanie otwiera ekran walki; wygrana usuwa potwora z mapy,
## przegrana przenosi bohatera na start piętra z pełnym HP.

signal battle_started(monster: Monster)
signal battle_finished(monster: Monster, won: bool)

const BATTLE_SCENE := preload("res://scenes/battle/battle.tscn")
const HERO_STATS := preload("res://data/battlers/hero.tres")

## Drużyna (do 4 bohaterów, kolejność = kolumna w walce). Puste = sam bohater.
@export var party_stats: Array[BattlerStats] = []

var in_battle := false
var party: Array[Battler] = []  # HP zostaje między walkami

var _hero: Hero
var _hero_start := Vector2i.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # działa też, gdy świat jest zapauzowany
	for stats in (party_stats if not party_stats.is_empty() else [HERO_STATS]):
		party.append(Battler.new(stats))
	for child in get_children():
		if child is Hero or child is Monster:
			child.process_mode = Node.PROCESS_MODE_PAUSABLE
		if child is Hero:
			_hero = child
			child.encountered.connect(_on_encounter)
		elif child is Monster:
			child.encountered.connect(_on_encounter)
	if _hero:
		_hero_start = _hero.cell


func _on_encounter(monster: Monster) -> void:
	if in_battle:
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
