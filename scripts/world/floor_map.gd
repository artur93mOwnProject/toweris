class_name FloorMap
extends Node2D
## Mapa w grze (okolica domu, las, wioska, piętro drzewa): łączy bohatera z potworami i przejściami.
## Spotkanie otwiera ekran walki; wygrana usuwa potwora z mapy,
## przegrana wczytuje ostatni zapis (DefeatPenalty), a bez zapisu przenosi bohatera na start mapy.
## Wejście na przejście (MapExit) przenosi na inną mapę; zamknięte przejście pokazuje dialog z powodem.
## Drzwi (Door) na kratce przejścia otwierają się, gdy bohater rusza w ich stronę, i zamykają za bohaterem, który z nich wyszedł.
## Klawisz akcji przed postacią albo obiektem (Interactable) zaczyna rozmowę dobraną do flag fabularnych.
## Obiekt pilnowany przez potwora (Interactable.guard) zamiast rozmowy zaczyna walkę ze strażnikiem.
## Przy próbie wyjścia z mapy sprawdza zasadzki (Ambush), np. King Slime po zebraniu drewna;
## po wygranej z zasadzki bohater wychodzi dalej, po przegranej zostaje na mapie.
## Rozmowa może zamknąć rozdział planszą (ChapterCard), np. koniec prologu u mamy.
## Po rozmowie ze sklepikarzem albo nauczycielem (TalkRule.trader) otwiera się okno ofert (TradeMenu).
## Esc otwiera menu z zakładkami (TabbedMenu), M od razu zakładkę mapy.
## Mapa z dzieckiem RandomEncounters (mapa świata) ma losowe walki: potwory pojawiają się tylko na czas
## walki i po każdym jej wyniku znikają.

signal battle_started(monster: Monster)
signal battle_finished(monster: Monster, result: Battle.Result)

const BATTLE_SCENE := preload("res://scenes/battle/battle.tscn")
const HERO_STATS := preload("res://data/battlers/hero.tres")
const TRIAL_LESSON := preload("res://data/dialogues/trial_lesson.tres")
const BATTLE_INTRO_HINT := preload("res://data/dialogues/tutorial_battle_intro.tres")
const BATTLE_VICTORY_HINT := preload("res://data/dialogues/tutorial_battle_victory.tres")
const FLEE_REST := 2.0  # po ucieczce potwór stoi tyle sekund
const LEAVE_SPEED := 90.0  # px/s: bieg do wyjścia po wygranej zasadzce
const INTERACT_TUTORIAL := preload("res://data/dialogues/tutorial_interact.tres")
const INTERACT_TUTORIAL_FLAG := "interact_tutorial_seen"
const MAP_TUTORIAL := preload("res://data/dialogues/tutorial_map.tres")
const MAP_TUTORIAL_FLAG := "map_tutorial_seen"  # po przyjęciu pierwszego zadania
const BATTLE_TUTORIAL_FLAG := "battle_tutorial_seen"  # podpowiedzi tylko w pierwszej wygranej walce

## Drużyna na start gry (do 4 bohaterów, kolejność = kolumna w walce). Puste = sam bohater.
## Używana tylko na pierwszym piętrze; potem drużyna przechodzi dalej w Game.party.
@export var party_stats: Array[BattlerStats] = []
## Flaga ustawiana przy pierwszym wejściu na obecny układ mapy. Zapis bez niej pochodzi ze starego układu,
## więc bohater zaczyna od wejścia, a nie w miejscu, które mogło zostać odcięte. Pusta = bez sprawdzania.
@export var layout_flag := ""

var in_battle := false
var party: Array[Battler]:
	get:
		return Game.party

var _hero: Hero
var _hero_start := Vector2i.ZERO
var _encounters: RandomEncounters  # null = na tej mapie nie ma losowych walk


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # działa też, gdy świat jest zapauzowany
	SaveService.open()  # ustawienia gracza, gdy mapa wystartowała bez ekranu tytułowego
	if Game.party.is_empty():
		for stats in (party_stats if not party_stats.is_empty() else [HERO_STATS]):
			Game.party.append(Battler.newcomer(stats))
	Game.gather_party()
	for child in get_children():
		if child is Hero or child is Monster or child is Townsperson:
			child.process_mode = Node.PROCESS_MODE_PAUSABLE
		if child is Hero:
			_hero = child
			child.encountered.connect(_on_encounter)
			child.step_started.connect(_on_hero_step_started)
			child.stepped.connect(_on_hero_stepped)
			child.bumped.connect(_on_hero_bumped)
			child.interacted.connect(_on_hero_interacted)
			child.menu_requested.connect(_on_menu_requested)
			child.map_requested.connect(_on_map_requested)
		elif child is Monster:
			child.encountered.connect(_on_encounter)
		elif child is RandomEncounters:
			_encounters = child
	if _hero:
		var hud := QuestHud.new()
		hud.name = "QuestHud"
		add_child(hud)
		var highlight := ActionHighlight.new(_hero)
		highlight.highlighted.connect(_on_target_highlighted)
		add_child(highlight)
		_hero_start = _hero.cell
		if Game.spawn_cell != Game.NO_SPAWN:
			_place_arriving_hero()


## Stawia bohatera, który przyszedł z innej mapy: na kratce przybycia albo na schodach, z których zejdzie.
func _place_arriving_hero() -> void:
	var spawn := Game.spawn_cell
	var walk := Game.spawn_walk
	var lift := Game.spawn_lift
	Game.spawn_cell = Game.NO_SPAWN
	Game.spawn_walk = []
	Game.spawn_lift = []
	if Game.spawn_from_save:
		_place_resumed_hero(spawn)
		return
	_hero_start = spawn
	if walk.is_empty():
		_hero.place_at(spawn)
		_hero.face(Game.spawn_facing)
		var door := _door_at(_hero.cell - _hero.facing)  # bohater właśnie wyszedł z tych drzwi
		if door:
			_close_door_behind(door)
		return
	_hero.place_at(StairWalk.start_for(spawn, walk), lift[0] if not lift.is_empty() else 0)
	_hero.modulate = StairWalk.HIDDEN
	await _hero.walk(walk, false, lift)
	_hero.face(Game.spawn_facing)


## Bohater z wczytanej gry: na zapisanej kratce albo najbliższej bezpiecznej.
func _place_resumed_hero(saved: Vector2i) -> void:
	Game.spawn_from_save = false
	if not layout_flag.is_empty() and not Game.has_flag(layout_flag):
		return
	var spot := ResumeSpot.find(saved, _hero.can_enter, _is_monster_at)
	if spot != ResumeSpot.NONE:
		_hero_start = spot
		_hero.place_at(spot)
	_hero.face(Game.spawn_facing)


func _is_monster_at(cell: Vector2i) -> bool:
	return get_tree().get_nodes_in_group("monsters").any(func(m: Monster) -> bool: return m.occupies(cell))


func _on_hero_stepped(cell: Vector2i) -> void:
	for moment: WalkAwayMoment in get_tree().get_nodes_in_group("walk_away_moments"):
		if moment.is_due(cell, Game.has_flag):
			await moment.play(_hero)
			return
	var exit := _exit_at(cell)
	if exit == null:
		_roll_encounter()
		return
	if exit.is_locked():
		return
	_hero.release_keys()
	var door := _door_at(cell)
	var ambush := _due_ambush()
	if ambush and not await _spring(ambush):
		if door:
			door.set_open(false)  # przegrana: bohater wraca na start mapy, drzwi się zamykają
		return
	if ambush:
		await _hero.run_to(Grid.to_position(cell), LEAVE_SPEED)  # z miejsca walki z powrotem do wyjścia
	if door:
		get_tree().paused = true  # bohater nie wycofa się, gdy drzwi stoją otwarte
		await door.open()
	if not exit.walk_in.is_empty():
		await _hero.walk(exit.walk_in, true, exit.walk_in_lift)  # schody: bohater wchodzi po stopniach i znika
	if exit.is_ending:
		SaveService.autosave(scene_file_path, exit.spawn_cell, exit.spawn_facing)  # „Kontynuuj” wraca na mapę
		Game.play_scene(exit.target_map)
		return
	Game.change_map(exit.target_map, exit.spawn_cell, exit.spawn_facing, exit.arrival_walk, exit.arrival_lift)


## Bohater rusza na kratkę drzwi, przez które da się wyjść: drzwi otwierają się, zanim do nich dojdzie.
func _on_hero_step_started(cell: Vector2i) -> void:
	var door := _door_at(cell)
	var exit := _exit_at(cell)
	if door and exit and not exit.is_locked():
		door.set_open(true)
		Sound.play(&"door")


func _on_hero_bumped(cell: Vector2i) -> void:
	var exit := _exit_at(cell)
	if exit and exit.locked_dialogue and not DialogueService.is_playing:
		_hero.release_keys()  # inaczej trzymany klawisz od razu powtórzyłby dialog
		DialogueService.play(exit.locked_dialogue)


## Przy pierwszym obrysie w grze: który klawisz działa.
func _on_target_highlighted() -> void:
	if Game.has_flag(INTERACT_TUTORIAL_FLAG):
		return
	Game.set_flag(INTERACT_TUTORIAL_FLAG)
	_hero.release_keys()
	DialogueService.play(INTERACT_TUTORIAL)


func _on_hero_interacted(cell: Vector2i) -> void:
	var target := _interactable_at(cell)
	if target == null or not target.accepts(_hero.facing) or DialogueService.is_playing or Game.changing_map:
		return
	var guard := target.active_guard()
	if guard:
		_hero.release_keys()
		var facing := _hero.facing
		await DialogueService.play(target.guarded_dialogue)
		if await _on_encounter(guard):
			_hero.face(facing)  # znowu patrzy na to, czego strażnik pilnował
		return
	if target.use() or target.talk == null:
		return
	var rule := target.talk.pick(TalkContext.new(Game.has_flag, Game.is_equipped))
	if rule == null:
		return
	_hero.release_keys()
	target.attend(_hero.cell)
	await DialogueService.play(rule.dialogue)
	rule.apply(Game.inventory, Game.wallet, Game.set_flag)
	if rule.rests:
		for member in Game.party:
			member.heal_full()
	if not rule.sound().is_empty():
		Sound.play(rule.sound())
	if rule.marks_done and not target.done_flag.is_empty():
		Game.set_flag(target.done_flag)
	var completed := Game.complete_quests()
	if rule.ends_mission() or not completed.is_empty():
		_autosave()
	for quest in completed:
		await DialogueService.play(quest.done_dialogue)
	if rule.marker == TalkRule.Marker.QUEST and not Game.has_flag(MAP_TUTORIAL_FLAG):
		Game.set_flag(MAP_TUTORIAL_FLAG)
		await DialogueService.play(MAP_TUTORIAL)
	if rule.duel:
		await _duel(target, rule)
	if rule.passes_night:
		await Game.pass_night(scene_file_path, _hero.cell, _hero.facing, rule.sets_flag)
		return
	if not rule.chapter_end.is_empty():
		await _show_chapter_end(rule.chapter_end)
	if rule.trader:
		await _open_trade(rule.trader)


## Pojedynek z rozmówcą: na czas walki zastępuje go potwór na tej samej kratce. Uciec się nie da.
## Po walce na próbę (Monster.spar) rozmowa jest zawsze ta sama, po próbie kandydata (Monster.trial) zależy od wyniku.
func _duel(rival: Interactable, rule: TalkRule) -> void:
	var fighter := _spawn_monster(rule.duel, rival.cell)
	rival.step_aside(true)
	var won := await _on_encounter(fighter, false)
	if is_instance_valid(fighter):
		fighter.vanish()
		fighter.queue_free()
	rival.step_aside(false)
	var words := rule.words_after_duel(won)
	if words:
		rival.attend(_hero.cell)
		await DialogueService.play(words)
	if not won and rule.duel_lost:
		await _learn_from_loss()


## Przegrana próba: trochę PD dla słabszego bohatera (TrialLesson).
func _learn_from_loss() -> void:
	var xp := TrialLesson.xp_for(party[0].level)
	if xp > 0:
		party[0].gain_xp(xp)
		await DialogueService.play(TRIAL_LESSON)


## Okno sklepu albo nauki; kupuje i uczy się pierwszy bohater, świat stoi do zamknięcia.
func _open_trade(trader: Trader) -> void:
	get_tree().paused = true
	var menu := TradeMenu.new()
	menu.name = "TradeMenu"
	add_child(menu)
	menu.open(trader, trader.offers(Game.party, Game.inventory), Game.wallet)
	await menu.closed
	get_tree().paused = false


## Plansza końca rozdziału na czarnym ekranie; świat stoi, dopóki gracz jej nie zamknie.
func _show_chapter_end(title_key: String) -> void:
	get_tree().paused = true
	var card := ChapterCard.new()
	card.name = "ChapterCard"
	add_child(card)
	await card.play(title_key)
	get_tree().paused = false


func _due_ambush() -> Ambush:
	for ambush: Ambush in get_tree().get_nodes_in_group("ambushes"):
		if ambush.is_due(Game.has_flag):
			return ambush
	return null


## Potwór wyskakuje, potem walka; zwraca, czy bohater wygrał.
func _spring(ambush: Ambush) -> bool:
	get_tree().paused = true  # bohater stoi, gdy ziemia się trzęsie
	await ambush.spring(_hero)
	get_tree().paused = false
	var won := await _on_encounter(ambush.monster, false)
	if not won:
		ambush.retreat()
	return won


func _on_map_requested() -> void:
	_open_menu(MenuTabs.Tab.MAP)


func _can_open_screen() -> bool:
	return not (in_battle or DialogueService.is_playing or Game.changing_map or get_tree().paused)


func _on_menu_requested() -> void:
	_open_menu(MenuTabs.Tab.HERO)


func _open_menu(tab: MenuTabs.Tab) -> void:
	if not _can_open_screen():
		return
	_hero.release_keys()
	get_tree().paused = true
	var menu := TabbedMenu.new(Game.party, Game.inventory, Game.wallet, self, get_node("Ground"), _hero.cell)
	menu.name = "TabbedMenu"
	menu.save_game = save_game
	add_child(menu)
	menu.open(tab)
	await menu.closed
	get_tree().paused = false


## Zapis gracza w miejscu, w którym stoi bohater (menu, System); false = nie udało się.
func save_game() -> bool:
	return SaveService.save_game(scene_file_path, _hero.cell, _hero.facing)


func _autosave() -> void:
	SaveService.autosave(scene_file_path, _hero.cell, _hero.facing)


func _interactable_at(cell: Vector2i) -> Interactable:
	for target: Interactable in get_tree().get_nodes_in_group("interactables"):
		if target.addressed_at(cell):
			return target
	return null


## Bohater właśnie wyszedł z tych drzwi: stoją otwarte, aż ekran się rozjaśni, potem się zamykają.
func _close_door_behind(door: Door) -> void:
	door.set_open(true)
	while Game.changing_map:
		await get_tree().process_frame
	await door.close_behind()


func _door_at(cell: Vector2i) -> Door:
	return Door.at(get_tree(), cell)


func _exit_at(cell: Vector2i) -> MapExit:
	for exit: MapExit in get_tree().get_nodes_in_group("map_exits"):
		if exit.contains(cell):
			return exit
	return null


## Losowa walka po kroku (mapa świata); potwory wyskakują obok bohatera.
func _roll_encounter() -> void:
	if _encounters == null or in_battle or Game.changing_map:
		return
	var group := _encounters.step()
	if group.is_empty():
		return
	await ambush(group)


## Potwory (sceny z `group`) wyskakują obok bohatera i zaczyna się walka; po niej znikają.
func ambush(group: Array[PackedScene]) -> void:
	_hero.release_keys()  # inaczej trzymany klawisz zrobiłby jeszcze krok
	var monsters := _spawn_group(group)
	await _fight(monsters, true)
	_remove_group(monsters)


func _spawn_group(group: Array[PackedScene]) -> Array[Monster]:
	var spots := EncounterSpots.find(_hero.cell, _hero.facing, group.size(), _hero.can_enter)
	var monsters: Array[Monster] = []
	for i in group.size():
		monsters.append(_spawn_monster(group[i], spots[i]))
	return monsters


## Potwory dodane tylko na czas walki: po ucieczce i przegranej nie mogą zostać na mapie.
func _remove_group(monsters: Array[Monster]) -> void:
	for monster in monsters:
		if is_instance_valid(monster):
			monster.vanish()
			monster.queue_free()


## Potwór z losowej walki: stoi w miejscu i żyje tylko do jej końca.
func _spawn_monster(scene: PackedScene, cell: Vector2i) -> Monster:
	var monster: Monster = scene.instantiate()
	monster.name = "Encounter" + monster.name
	monster.wander = false
	monster.position = Grid.to_position(cell)
	monster.ground = get_node("Ground")
	monster.obstacles = get_node("Obstacles")
	monster.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(monster, true)
	return monster


## Walka z potworem z mapy i jego towarzyszami (Monster.companions); zwraca, czy bohater wygrał.
## `can_flee` = false przy zasadzce (i później przy bossach): z takiej walki nie da się uciec.
func _on_encounter(monster: Monster, can_flee := true) -> bool:
	if in_battle or Game.changing_map:
		return false
	if can_flee and monster.stats.is_boss:
		_autosave()  # po przegranej z bossem próbuje się od razu znowu, a nie od ostatniego ogniska
	var companions := _spawn_group(monster.companions)
	var monsters: Array[Monster] = [monster]
	monsters.append_array(companions)
	var won := await _fight(monsters, can_flee)
	_remove_group(companions)
	return won


## Walka z grupą potworów stojących na mapie; zwraca, czy bohater wygrał.
func _fight(monsters: Array[Monster], can_flee: bool) -> bool:
	if in_battle or Game.changing_map:
		return false
	in_battle = true
	get_tree().paused = true
	Sound.play(&"encounter")
	battle_started.emit(monsters[0])
	var battle: Battle = BATTLE_SCENE.instantiate()
	battle.bestiary = Game.bestiary
	battle.wallet = Game.wallet
	var terms := FightTerms.new(monsters[0].spar, monsters[0].trial, monsters[0].forgiving)
	battle.inventory = terms.bag(Game.inventory)
	if terms.is_free():
		battle.spar = Spar.new(Game.inventory)
	add_child(battle)
	var enemies: Array[Battler] = []
	for monster in monsters:
		enemies.append(Battler.new(monster.stats))
		Game.bestiary.see(monster.stats)
	var heroes: Array[Hero] = [_hero]
	battle.stage_on(self, heroes, monsters, _hero.can_enter, terms.allows_fleeing(can_flee))
	var tutorial := not Game.has_flag(BATTLE_TUTORIAL_FLAG)
	battle.start(terms.fighters(party), enemies, BATTLE_INTRO_HINT if tutorial else null, BATTLE_VICTORY_HINT if tutorial else null)
	var result: Battle.Result = await battle.finished
	var won := result == Battle.Result.WON
	var after_battle: Array[Dialogue] = []
	if won:
		Game.set_flag(BATTLE_TUTORIAL_FLAG)
		for monster in monsters:
			if not monster.defeat_flag.is_empty():
				Game.set_flag(monster.defeat_flag)
			if monster.defeat_dialogue:
				after_battle.append(monster.defeat_dialogue)
			monster.vanish()
			monster.queue_free()
	elif result == Battle.Result.FLED:
		for monster in monsters:
			monster.rest(FLEE_REST)  # po ucieczce potwór chwilę stoi, żeby bohater zdążył odejść
	get_tree().paused = false
	in_battle = false
	if not won and terms.is_done(won) and not monsters[0].defeat_flag.is_empty():
		Game.set_flag(monsters[0].defeat_flag)
	if terms.is_done(won) and monsters.any(func(m: Monster) -> bool: return not m.defeat_flag.is_empty()):
		_autosave()  # strażnik, boss albo próba
	if _encounters:
		_encounters.reset()
	battle_finished.emit(monsters[0], result)
	var lesson := BossLesson.xp_for(monsters[0].stats, party[0].level)
	if result == Battle.Result.LOST and not terms.is_free() and not Game.return_to_last_save(lesson):
		DefeatPenalty.apply(party, Game.wallet)  # bez zapisu: początek mapy
		BossLesson.teach(party, lesson)
		_hero.place_at(_hero_start)
	for dialogue in after_battle:
		await DialogueService.play(dialogue)
	return won
