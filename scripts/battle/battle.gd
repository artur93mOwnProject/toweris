class_name Battle
extends CanvasLayer
## Walka turowa na mapie. Na początku mapa przygasa (BattleBackdrop), pozostałe potwory znikają, a bohater
## i potwór wybiegają na środek ekranu, po dwóch stronach areny (BattleArena). Na dole duży kwiat komend
## (FlowerMenu: Atak, Umiejętności, Obrona, Przedmioty, Ucieczka), w prawym dolnym rogu karty drużyny
## (PartyCard), nad potworem nazwa, pasek HP i zamiar (BattlerTag), u góry kolejka tur (TurnOrderBar).
## Atak: postać doskakuje do celu, uderza i wraca. Po walce wszyscy wracają na swoje kratki.
## Przedmioty otwierają ekran ekwipunku; zmiana broni zużywa turę, wyjście bez zmiany wraca do kwiatu.
## Potwór z pancerzem (Guard) odbija zwykłe ataki; cios rozbijający pancerz go rozbija, a pancerz
## po kilku rundach odrasta. Pierwsze odbicie może nauczyć bohatera takiego ciosu (BattlerStats.guard_lesson).
## Użycie: add_child(battle); battle.stage_on(...); battle.start(party, enemies); var result: Result = await battle.finished
## Pierwsza walka w grze może dostać podpowiedzi (dialogi): przed pierwszym wyborem i po zwycięstwie.

signal finished(result: Result)

enum Result { WON, LOST, FLED }

const MAX_PARTY := 4
const RUN_SPEED := 220.0  ## bieg na arenę i z powrotem (piksele na sekundę)
const DASH_SPEED := 520.0  ## doskok do celu przy ataku
const DASH_GAP := 22.0  ## atakujący staje tyle pikseli przed celem
const HOP_HEIGHT := 6.0  ## potwór skacze w biegu
const HOP_TIME := 0.2
const SKILL_SHAKE := 2  ## umiejętność trzęsie kamerą (piksele)
const CAMERA_TIME := 0.45
const ACTOR_Z := 90  ## walczący nad przyciemnieniem mapy
const BACKDROP_Z := 80
const FX_Z := 100  ## efekty, liczby i znaczniki nad wszystkim
const END_DELAY := 1.0
const MESSAGE_TIME := 1.2
const MESSAGE_RECT := Rect2(100, 30, 280, 22)
const ORDER_TOP := 6.0
const CARD_MARGIN := Vector2(8, 6)  ## karty drużyny od prawego dolnego rogu

const GUARD_TINT := Color(0.72, 0.85, 1.0)  # potwór w całym pancerzu jest chłodniejszy, „lśniący”
const GUARD_SHEEN := preload("res://data/materials/guard_sheen.tres")  # i przebiega po nim połysk

## Plecak drużyny (bronie do zmiany w walce); ustaw przed start(). null = Przedmioty zamknięte.
var inventory: Inventory

var _party: Array[Battler] = []
var _enemies: Array[Battler] = []
var _heroes: Array[Hero] = []
var _monsters: Array[Monster] = []
var _can_flee := true
var _can_stand := Callable()  # (cell: Vector2i) -> bool: czy na kratce można stanąć (arena omija drzewa)
var _failed_flees := 0
var _actors := {}  # Battler -> BattleActor
var _homes := {}  # Battler -> pozycja na mapie przed walką (globalna)
var _home_z := {}  # Battler -> z_index węzła przed walką
var _tags := {}  # Battler (potwór) -> BattlerTag
var _cards := {}  # Battler (bohater) -> PartyCard
var _hidden: Array[Node2D] = []  # inne potwory schowane na czas walki
var _cover := ArenaCover.new()  # drzewa i obiekty z pola walki znikają na czas walki
var _menu: FlowerMenu
var _order_bar: TurnOrderBar
var _message_panel: Panel
var _message: Label
var _fx_root: Node2D
var _backdrop: BattleBackdrop
var _camera: Camera2D
var _camera_mode := Node.PROCESS_MODE_INHERIT  # tryb kamery przed walką (w walce działa mimo pauzy)
var _effects: BattleEffects
var _arena: BattleArena
var _intro_hint: Dialogue
var _victory_hint: Dialogue
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("battles")  # DialogueService pokazuje wtedy dialogi u góry
	_rng.randomize()


## Gdzie toczy się walka: `world` to korzeń mapy, `heroes` i `monsters` to postacie na mapie
## (kolejno jak w drużynie i wśród wrogów); `can_stand`: (cell: Vector2i) -> bool, gdzie wolno stanąć;
## `can_flee` = false przy zasadzce i bossie.
func stage_on(world: Node2D, heroes: Array[Hero], monsters: Array[Monster], can_stand: Callable, can_flee := true) -> void:
	_can_stand = can_stand
	_heroes = heroes
	_monsters = monsters
	_can_flee = can_flee
	_camera = get_viewport().get_camera_2d()
	_backdrop = BattleBackdrop.new()
	_backdrop.z_index = BACKDROP_Z
	_backdrop.modulate.a = 0.0
	_backdrop.process_mode = Node.PROCESS_MODE_ALWAYS  # mapa stoi w pauzie, tło walki nie
	world.add_child(_backdrop)
	_fx_root = Node2D.new()
	_fx_root.name = "BattleFx"
	_fx_root.z_index = FX_Z
	_fx_root.process_mode = Node.PROCESS_MODE_ALWAYS
	world.add_child(_fx_root)


## `intro_hint` i `victory_hint` (opcjonalne): podpowiedzi samouczka w pierwszej walce.
func start(party: Array[Battler], enemies: Array[Battler], intro_hint: Dialogue = null, victory_hint: Dialogue = null) -> void:
	assert(party.size() <= MAX_PARTY, "Drużyna może mieć najwyżej %d bohaterów" % MAX_PARTY)
	assert(party.size() == _heroes.size() and enemies.size() == _monsters.size(), "Najpierw stage_on() z postaciami z mapy")
	_party = party
	_enemies = enemies
	_intro_hint = intro_hint
	_victory_hint = victory_hint
	_build()
	_run()


## Czy któryś żywy potwór ma cały pancerz (test w grze wybiera wtedy cios rozbijający).
func enemy_guard_up() -> bool:
	return _enemies.any(func(e: Battler) -> bool: return e.is_alive() and e.has_guard_up())


# --- Przebieg walki ---

func _run() -> void:
	await _enter_arena()
	var names := ", ".join(_enemies.map(func(e: Battler) -> String: return e.display_name()))
	await _say(tr("BATTLE_APPEARS") % names, 1.0)
	await DialogueService.play(_intro_hint)  # pusty = nic
	while true:
		await _regrow_guards()
		for member in _party:
			if not member.is_alive():
				continue
			member.defending = false  # obrona trwa do następnej własnej tury
			_show_turn(member)
			var choice := await _choose_command(member)
			match choice[0]:
				FlowerMenu.CMD_EQUIP:
					await _say(tr("BATTLE_EQUIPS") % member.display_name(), MESSAGE_TIME)
				FlowerMenu.CMD_DEFEND:
					member.defend()
					_refresh()
					await _say(tr("BATTLE_DEFENDS") % member.display_name(), MESSAGE_TIME)
				FlowerMenu.CMD_FLEE:
					if await _try_flee():
						await _end(Result.FLED)
						return
				_:
					await _attack(member, _first_alive(_enemies), choice[1])
			if _first_alive(_enemies) == null:
				await _end(Result.WON)
				return
		for enemy in _enemies:
			if not enemy.is_alive():
				continue
			_show_turn(enemy)
			await _attack(enemy, _random_alive(_party))
			if _first_alive(_party) == null:
				await _end(Result.LOST)
				return


## Gracz wybiera działanie dla `member` w kwiecie; zwraca [klucz komendy, umiejętność albo null].
## Przedmioty wracają tu tylko wtedy, gdy broń naprawdę zmieniono (inaczej kwiat otwiera się znowu).
func _choose_command(member: Battler) -> Array:
	var cursor_on := ""
	while true:
		_refresh(member)
		_menu.open(member, inventory != null, _can_flee, cursor_on)
		var choice: Array = await _menu.chosen
		if choice[0] != FlowerMenu.CMD_EQUIP or await _change_equipment(member):
			_refresh()
			return choice
		cursor_on = FlowerMenu.CMD_EQUIP
	return []


## Ekran ekwipunku nad walką; zwraca, czy broń się zmieniła.
func _change_equipment(member: Battler) -> bool:
	var before := member.equipment.weapon
	var menu := EquipmentMenu.new()
	add_child(menu)
	menu.open(member, inventory)
	await menu.closed
	return member.equipment.weapon != before


## Próba ucieczki: każda nieudana podnosi szansę następnej (FleeRule); nieudana zużywa turę.
func _try_flee() -> bool:
	if FleeRule.succeeds(_failed_flees, _rng.randf()):
		await _say(tr("BATTLE_FLED"), MESSAGE_TIME)
		return true
	_failed_flees += 1
	await _say(tr("BATTLE_FLEE_FAILED"), MESSAGE_TIME)
	return false


## Atak zwykły (`skill` = null) albo umiejętnością (płaci SP, mocniejszy cios): doskok, cios, powrót.
func _attack(attacker: Battler, target: Battler, skill: Skill = null) -> void:
	var actor: BattleActor = _actors[attacker]
	var victim: BattleActor = _actors[target]
	var spot := actor.feet()
	var toward := (victim.feet() - spot).normalized()
	if skill:
		attacker.spend_sp(skill)
		_refresh()
		_say(tr("BATTLE_USES_SKILL") % [attacker.display_name(), tr(skill.display_name)])
	else:
		_say(tr("BATTLE_ATTACKS") % attacker.display_name())
	await _move(actor, victim.feet() - toward * DASH_GAP, DASH_SPEED)
	if target.guard and target.guard.blocks(skill):
		await _blocked(attacker, target, toward)
	else:
		await _strike(attacker, target, skill, toward)
	await _move(actor, spot, DASH_SPEED)
	_face_opponents(attacker)
	_message_panel.hide()


func _strike(attacker: Battler, target: Battler, skill: Skill, toward: Vector2) -> void:
	var victim: BattleActor = _actors[target]
	if target.guard and target.guard.breaks(skill):
		target.guard.shatter()
		_say(tr("BATTLE_GUARD_BROKEN") % target.display_name())
	var taken := target.take_damage(attacker.roll_damage(skill, _rng))
	var strong := skill != null
	if strong:
		_effects.shake(SKILL_SHAKE)
	_effects.number(victim, taken, BattleEffects.COLOR_SKILL if strong else UiStyle.COLOR_TEXT)
	await _effects.hit(victim, toward, &"slash" if _party.has(attacker) else &"spark", strong)
	_refresh()
	if not target.is_alive():
		await _knock_out(target)
	await get_tree().create_timer(0.25).timeout


## Cios odbił się od pancerza (0 obrażeń); może to być lekcja nowego ciosu.
func _blocked(attacker: Battler, target: Battler, toward: Vector2) -> void:
	_effects.number(_actors[target], 0, BattleEffects.COLOR_BLOCKED)
	await _effects.hit(_actors[target], toward, &"spark", false)
	await _say(tr("BATTLE_GUARD_BLOCK"), MESSAGE_TIME)
	var lesson := target.stats.guard_lesson
	if lesson and _party.has(attacker) and not attacker.knows_guard_breaker():
		await DialogueService.play(target.stats.guard_lesson_dialogue)
		attacker.learn(lesson)
		await _say(tr("BATTLE_LEARNED") % [attacker.display_name(), tr(lesson.display_name)], MESSAGE_TIME)


## Początek rundy: rozbite pancerze, którym minął czas, odrastają.
func _regrow_guards() -> void:
	for enemy in _enemies:
		if enemy.is_alive() and enemy.guard and enemy.guard.tick():
			_refresh()
			await _say(tr("BATTLE_GUARD_RESTORED") % enemy.display_name(), MESSAGE_TIME)
	_refresh()


func _end(result: Result) -> void:
	_order_bar.hide()
	if result != Result.FLED:
		await _say(tr("BATTLE_VICTORY") if result == Result.WON else tr("BATTLE_DEFEAT"), END_DELAY)
	if result == Result.WON:
		await _give_rewards()
		await DialogueService.play(_victory_hint)
	_message_panel.hide()
	for card: PartyCard in _cards.values():
		card.hide()
	for tag: BattlerTag in _tags.values():
		tag.hide()
	await _leave_arena()
	finished.emit(result)
	queue_free()


## PD dostają tylko bohaterowie, którzy dotrwali do końca walki (jak w FF).
func _give_rewards() -> void:
	var xp := 0
	for e in _enemies:
		xp += e.stats.xp_reward
	if xp <= 0:
		return
	await _say(tr("BATTLE_XP_GAINED") % xp, MESSAGE_TIME)
	for member in _party:
		if not member.is_alive():
			continue
		if member.gain_xp(xp) > 0:
			_refresh()
			await _say(tr("BATTLE_LEVEL_UP") % [member.display_name(), member.level], MESSAGE_TIME)


# --- Arena na mapie ---

## Mapa przygasa, inne potwory i obiekty z pola walki znikają, walczący wybiegają na arenę, kamera staje
## na jej środku.
func _enter_arena() -> void:
	var view := get_viewport().get_visible_rect().size
	_arena = BattleArena.layout(_actors[_party[0]].feet(), _actors[_enemies[0]].feet(), _map_rect(), view,
			_can_stand, _party.size(), _enemies.size())
	_backdrop.show_at(_arena.center, view, (_arena.hero_spots[0] + _arena.monster_spots[0]) / 2.0)
	_hide_bystanders()
	_clear_field()
	_hold_camera()
	_move_camera(_arena.center)
	var runs: Array[Array] = []  # [BattleActor, punkt]
	for i in _party.size():
		runs.append([_actors[_party[i]], _arena.hero_spots[i]])
	for i in _enemies.size():
		runs.append([_actors[_enemies[i]], _arena.monster_spots[i]])
	await _move_all(runs)
	for b: Battler in _actors:
		_face_opponents(b)


## Po walce: wszyscy wracają na swoje kratki, kamera do bohatera, mapa się rozjaśnia, obiekty wracają.
func _leave_arena() -> void:
	_menu.hide()
	_backdrop.hide_away()
	_move_camera(_homes[_party[0]])
	var uncover := create_tween().set_parallel()
	uncover.tween_interval(BattleBackdrop.FADE_TIME)
	_cover.uncover(uncover)
	var runs: Array[Array] = []
	for b: Battler in _actors:
		if b.is_alive() or _party.has(b):
			runs.append([_actors[b], _homes[b]])
	await _move_all(runs)
	if uncover.is_running():
		await uncover.finished
	for b: Battler in _actors:
		var actor: BattleActor = _actors[b]
		actor.node.global_position = _homes[b]
		actor.node.z_index = _home_z[b]
		actor.visual.process_mode = Node.PROCESS_MODE_INHERIT
		if b.is_alive() or _party.has(b):
			actor.visual.modulate = Color.WHITE
			actor.visual.material = null
	_heroes[0].face(Vector2i.RIGHT if _homes[_enemies[0]].x >= _homes[_party[0]].x else Vector2i.LEFT)
	_release_camera()
	for node in _hidden:
		node.show()
	_cover.put_back()
	_backdrop.queue_free()
	_fx_root.queue_free()


## Wszyscy biegną naraz (`runs`: pary [BattleActor, punkt]); czeka, aż dobiegnie ostatni.
func _move_all(runs: Array[Array]) -> void:
	var slowest := runs[0]
	for run in runs:
		if (run[0] as BattleActor).feet().distance_to(run[1]) > (slowest[0] as BattleActor).feet().distance_to(slowest[1]):
			slowest = run
	for run in runs:
		if run != slowest:
			_move(run[0], run[1], RUN_SPEED)
	await _move(slowest[0], slowest[1], RUN_SPEED)


## Inne potwory na mapie znikają na czas walki.
func _hide_bystanders() -> void:
	for node: Node2D in get_tree().get_nodes_in_group("monsters"):
		if not _monsters.has(node) and node.visible:
			node.hide()
			_hidden.append(node)


## Drzewa, kamienie i kłody (obiekty i kafelki warstwy przeszkód), które nachodzą na pole walki, znikają.
func _clear_field() -> void:
	var layers: Array[TileMapLayer] = []
	if _heroes[0].obstacles:
		layers.append(_heroes[0].obstacles)
	var tween := create_tween().set_parallel()
	tween.tween_interval(BattleBackdrop.FADE_TIME)
	_cover.cover(get_tree(), layers, _arena.field(), tween)


## Bieg postaci do punktu `to` (globalnie): bohater biegnie z animacją chodu, potwór podskakuje.
func _move(actor: BattleActor, to: Vector2, speed: float) -> void:
	var distance := actor.feet().distance_to(to)
	if distance < 1.0:
		return
	if actor.node is Hero:
		await (actor.node as Hero).run_to(to, speed)
		return
	var time := distance / speed
	var hops := maxi(1, roundi(time / HOP_TIME))
	var base_y: float = actor.visual.offset.y
	var arc := create_tween()
	for i in hops:
		arc.tween_property(actor.visual, "offset:y", base_y - HOP_HEIGHT, time / hops / 2.0)
		arc.tween_property(actor.visual, "offset:y", base_y, time / hops / 2.0)
	var move := create_tween()
	move.tween_property(actor.node, "global_position", to.round(), time)
	await move.finished


## Postać patrzy na drugą stronę areny (bohaterowie w prawo, potwory w lewo).
func _face_opponents(battler: Battler) -> void:
	var actor: BattleActor = _actors[battler]
	if actor.node is Hero:
		(actor.node as Hero).face(Vector2i.RIGHT)
	elif actor.visual is AnimatedSprite2D:
		(actor.visual as AnimatedSprite2D).flip_h = true  # potwory domyślnie patrzą w prawo


## Kamera na czas walki: odczepiona od bohatera (stoi, gdy on biega) i działa mimo pauzy świata.
func _hold_camera() -> void:
	if _camera == null:
		return
	_camera_mode = _camera.process_mode
	_camera.process_mode = Node.PROCESS_MODE_ALWAYS
	var at := _camera.global_position
	_camera.top_level = true
	_camera.global_position = at


## Kamera wraca pod bohatera (po powrocie wszystkich na kratki).
func _release_camera() -> void:
	if _camera == null:
		return
	_camera.top_level = false
	_camera.position = Vector2.ZERO
	_camera.offset = Vector2.ZERO
	_camera.process_mode = _camera_mode


## Kamera płynnie jedzie, aż środek ekranu stanie w punkcie mapy `point`.
func _move_camera(point: Vector2) -> void:
	if _camera == null:
		return
	var tween := create_tween()
	tween.tween_property(_camera, "global_position", point.round(), CAMERA_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


## Prostokąt mapy w pikselach (granice kamery bohatera).
func _map_rect() -> Rect2:
	if _camera == null:
		return Rect2(-100000, -100000, 200000, 200000)
	var from := Vector2(_camera.limit_left, _camera.limit_top)
	return Rect2(from, Vector2(_camera.limit_right, _camera.limit_bottom) - from)


# --- Efekty ---

## Kolor postaci na polu walki: potwór w całym pancerzu ma chłodny odcień.
func _base_color(battler: Battler) -> Color:
	return GUARD_TINT if battler.has_guard_up() else Color.WHITE


func _knock_out(battler: Battler) -> void:
	_refresh()
	if not _party.has(battler):
		await _effects.dissolve(_actors[battler])  # potwór znika piksel po pikselu
		return
	var tween := create_tween()
	tween.tween_property(_actors[battler].visual, "modulate", UiStyle.COLOR_DISABLED, 0.3)
	await tween.finished


func _say(text: String, hold := 0.0) -> void:
	_message.text = text
	_message_panel.show()
	if hold > 0.0:
		await get_tree().create_timer(hold).timeout
		_message_panel.hide()


# --- Budowa ---

func _build() -> void:
	_effects = BattleEffects.new()
	_effects.fx_root = _fx_root
	_effects.camera = _camera
	add_child(_effects)
	for i in _party.size():
		_add_actor(_party[i], _heroes[i])
	for i in _enemies.size():
		_add_actor(_enemies[i], _monsters[i])
		var tag := BattlerTag.new()
		_fx_root.add_child(tag)
		tag.setup(_enemies[i], _actors[_enemies[i]])
		_tags[_enemies[i]] = tag
	var view := get_viewport().get_visible_rect().size
	for i in _party.size():
		var card := PartyCard.create(_party[i])
		card.position = view - CARD_MARGIN - PartyCard.SIZE - Vector2(0, i * (PartyCard.SIZE.y + 2))
		add_child(card)
		_cards[_party[i]] = card
	_order_bar = TurnOrderBar.new()
	_order_bar.position.y = ORDER_TOP
	add_child(_order_bar)
	_menu = FlowerMenu.new()
	add_child(_menu)
	_message_panel = UiStyle.make_panel(MESSAGE_RECT)
	add_child(_message_panel)
	_message = UiStyle.make_label("")
	_message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_message_panel.add_child(_message)
	_message_panel.hide()
	_refresh()


func _add_actor(battler: Battler, map_node: Node2D) -> void:
	var actor := BattleActor.new(map_node)
	actor.visual.process_mode = Node.PROCESS_MODE_ALWAYS  # animacja spoczynku gra mimo pauzy świata
	_home_z[battler] = actor.node.z_index
	actor.node.z_index = ACTOR_Z
	_actors[battler] = actor
	_homes[battler] = actor.feet()


## Odświeża karty drużyny (`current` wybiera komendę), znaczniki potworów i wygląd pancerza.
func _refresh(current: Battler = null) -> void:
	for b: Battler in _cards:
		_cards[b].refresh(b == current)
	for b: Battler in _tags:
		_tags[b].refresh()
	for e in _enemies:
		if e.is_alive():
			var visual: Node2D = _actors[e].visual
			visual.modulate = _base_color(e)
			visual.material = GUARD_SHEEN if e.has_guard_up() else null


func _show_turn(current: Battler) -> void:
	var heads := {}
	for b: Battler in _actors:
		heads[b] = _actors[b].head()
	_order_bar.show_round(TurnOrder.round(_party, _enemies), heads, current)
	_refresh(current if _party.has(current) else null)


func _first_alive(list: Array[Battler]) -> Battler:
	for b in list:
		if b.is_alive():
			return b
	return null


func _random_alive(list: Array[Battler]) -> Battler:
	var alive := list.filter(func(b: Battler) -> bool: return b.is_alive())
	return alive[_rng.randi() % alive.size()]
