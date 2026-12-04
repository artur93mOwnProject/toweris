class_name FloorMap
extends Node2D
## Mapa w grze (okolica domu, las, wioska, piętro drzewa): łączy bohatera z potworami i przejściami.
## Spotkanie otwiera ekran walki; wygrana usuwa potwora z mapy,
## przegrana przenosi bohatera na start mapy z pełnym HP.
## Wejście na przejście (MapExit) przenosi na inną mapę; zamknięte przejście pokazuje dialog z powodem.
## Klawisz akcji przed postacią (Npc) zaczyna rozmowę dobraną do flag fabularnych.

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
			child.bumped.connect(_on_hero_bumped)
			child.interacted.connect(_on_hero_interacted)
		elif child is Monster:
			child.encountered.connect(_on_encounter)
	if _hero:
		if Game.spawn_cell != Game.NO_SPAWN:
			_hero.place_at(Game.spawn_cell)
			_hero.face(Game.spawn_facing)
			Game.spawn_cell = Game.NO_SPAWN
		_hero_start = _hero.cell


func _on_hero_stepped(cell: Vector2i) -> void:
	var exit := _exit_at(cell)
	if exit and not exit.is_locked():
		_hero.release_keys()
		Game.change_map(exit.target_map, exit.spawn_cell, exit.spawn_facing)


func _on_hero_bumped(cell: Vector2i) -> void:
	var exit := _exit_at(cell)
	if exit and exit.locked_dialogue and not DialogueService.is_playing:
		_hero.release_keys()  # inaczej trzymany klawisz od razu powtórzyłby dialog
		DialogueService.play(exit.locked_dialogue)


func _on_hero_interacted(cell: Vector2i) -> void:
	var npc := _npc_at(cell)
	if npc == null or npc.talk == null or DialogueService.is_playing or Game.changing_map:
		return
	var rule := npc.talk.pick(Game.has_flag)
	if rule == null:
		return
	_hero.release_keys()
	await DialogueService.play(rule.dialogue)
	if not rule.sets_flag.is_empty():
		Game.set_flag(rule.sets_flag)


func _npc_at(cell: Vector2i) -> Npc:
	for npc: Npc in get_tree().get_nodes_in_group("npcs"):
		if npc.blocks(cell):
			return npc
	return null


func _exit_at(cell: Vector2i) -> MapExit:
	for exit: MapExit in get_tree().get_nodes_in_group("map_exits"):
		if exit.contains(cell):
			return exit
	return null


func _on_encounter(monster: Monster) -> void:
	if in_battle or Game.changing_map:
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
