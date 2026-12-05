class_name Battle
extends CanvasLayer
## Walka turowa na mapie, w miejscu spotkania: bohater i potwór odskakują od siebie (BattleStage),
## kamera ustawia się między nimi, a ciosy, liczby i efekty dzieją się na prawdziwej mapie.
## Tura: każdy żywy bohater wybiera działanie w menu-kwiecie (FlowerMenu: atak, umiejętność za SP albo
## ekwipunek), potem atakują potwory. Nad potworem ikona zamiaru (EnemyIntent), pod postaciami paski HP/SP
## (BattlerTag), u góry kolejka tur (TurnOrderBar).
## Equip otwiera ekran ekwipunku; zmiana broni zużywa turę, wyjście bez zmiany wraca do kwiatu.
## Potwór z pancerzem (Guard) odbija zwykłe ataki; cios rozbijający pancerz go rozbija, a pancerz
## po kilku rundach odrasta. Pierwsze odbicie może nauczyć bohatera takiego ciosu (BattlerStats.guard_lesson).
## Użycie: add_child(battle); battle.stage_on(...); battle.start(party, enemies); var won: bool = await battle.finished
## Pierwsza walka w grze może dostać podpowiedzi (dialogi): przed pierwszym wyborem i po zwycięstwie.

signal finished(won: bool)

const MAX_PARTY := 4
const LUNGE := 10.0  # o ile atakujący wyskakuje w stronę celu
const SKILL_LUNGE := 22.0  # umiejętność: dłuższy wyskok
const SKILL_SHAKE := 2  # umiejętność trzęsie kamerą (piksele)
const HOP_TIME := 0.22  # odskok na miejsce walki
const HOP_HEIGHT := 6.0
const CAMERA_TIME := 0.35  # kamera przesuwa się między walczących i wraca po walce
const FX_Z := 100  # efekty, liczby i paski nad całą mapą
const END_DELAY := 1.0
const MESSAGE_TIME := 1.2
const MESSAGE_RECT := Rect2(130, 6, 220, 22)
const ORDER_POSITION := Vector2(6, 32)  # kolejka tur pod napisami u góry

const GUARD_TINT := Color(0.72, 0.85, 1.0)  # potwór w całym pancerzu jest chłodniejszy, „lśniący”
const GUARD_SHEEN := preload("res://data/materials/guard_sheen.tres")  # i przebiega po nim połysk

## Plecak drużyny (bronie do zmiany w walce); ustaw przed start(). null = bez ekwipunku w kwiecie.
var inventory: Inventory

var _party: Array[Battler] = []
var _enemies: Array[Battler] = []
var _heroes: Array[Hero] = []
var _monsters: Array[Monster] = []
var _can_stand: Callable
var _actors := {}  # Battler -> BattleActor
var _tags := {}  # Battler -> BattlerTag
var _menu: FlowerMenu
var _order_bar: TurnOrderBar
var _message_panel: Panel
var _message: Label
var _fx_root: Node2D
var _camera: Camera2D
var _effects: BattleEffects
var _intro_hint: Dialogue
var _victory_hint: Dialogue
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("battles")  # DialogueService pokazuje wtedy dialogi u góry
	_rng.randomize()


## Gdzie toczy się walka: `world` to korzeń mapy, `heroes` i `monsters` to postacie na mapie
## (kolejno jak w drużynie i wśród wrogów), `can_stand`: (cell: Vector2i) -> bool dla odskoku.
func stage_on(world: Node2D, heroes: Array[Hero], monsters: Array[Monster], can_stand: Callable) -> void:
	_heroes = heroes
	_monsters = monsters
	_can_stand = can_stand
	_fx_root = Node2D.new()
	_fx_root.name = "BattleFx"
	_fx_root.z_index = FX_Z
	_fx_root.process_mode = Node.PROCESS_MODE_ALWAYS  # mapa stoi w pauzie, efekty i paski nie
	world.add_child(_fx_root)
	_camera = get_viewport().get_camera_2d()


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
	await _arrange()
	var names := ", ".join(_enemies.map(func(e: Battler) -> String: return e.display_name()))
	await _say(tr("BATTLE_APPEARS") % names, 1.0)
	await DialogueService.play(_intro_hint)  # pusty = nic
	while true:
		await _regrow_guards()
		for member in _party:
			if not member.is_alive():
				continue
			_show_order(member)
			var choice := await _choose_command(member)
			if choice[0] == FlowerMenu.CMD_EQUIP:
				await _say(tr("BATTLE_EQUIPS") % member.display_name(), MESSAGE_TIME)
			else:
				await _attack(member, _first_alive(_enemies), choice[1])
			if _first_alive(_enemies) == null:
				await _end(true)
				return
		for enemy in _enemies:
			if not enemy.is_alive():
				continue
			_show_order(enemy)
			await _attack(enemy, _random_alive(_party))
			if _first_alive(_party) == null:
				await _end(false)
				return


## Gracz wybiera działanie dla `member` w kwiecie; zwraca [klucz komendy, umiejętność albo null].
## Equip wraca tu tylko wtedy, gdy bronią naprawdę zamieniono (inaczej kwiat otwiera się znowu).
func _choose_command(member: Battler) -> Array:
	var cursor_on := ""
	while true:
		_refresh()
		_menu.place(_to_screen(_actors[member].center()))
		_menu.open(member, inventory != null, cursor_on)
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


## Atak zwykły (`skill` = null) albo umiejętnością (płaci SP, mocniejszy cios).
func _attack(attacker: Battler, target: Battler, skill: Skill = null) -> void:
	var actor: BattleActor = _actors[attacker]
	var victim: BattleActor = _actors[target]
	var toward := (victim.feet() - actor.feet()).normalized()
	if skill:
		attacker.spend_sp(skill)
		_refresh()
		_say(tr("BATTLE_USES_SKILL") % [attacker.display_name(), tr(skill.display_name)])
	else:
		_say(tr("BATTLE_ATTACKS") % attacker.display_name())
	var home := actor.node.position
	var lunge := create_tween()
	lunge.tween_property(actor.node, "position", (home + toward * (SKILL_LUNGE if skill else LUNGE)).round(), 0.12)
	lunge.tween_property(actor.node, "position", home, 0.12)
	await lunge.finished
	if target.guard and target.guard.blocks(skill):
		await _blocked(attacker, target, toward)
		return
	if target.guard and target.guard.breaks(skill):
		target.guard.shatter()
		_say(tr("BATTLE_GUARD_BROKEN") % target.display_name())
	var damage := attacker.roll_damage(skill, _rng)
	target.take_damage(damage)
	var strong := skill != null
	if strong:
		_effects.shake(SKILL_SHAKE)
	_effects.number(victim, damage, BattleEffects.COLOR_SKILL if strong else UiStyle.COLOR_TEXT)
	await _effects.hit(victim, toward, &"slash" if _party.has(attacker) else &"spark", strong)
	_refresh()
	if not target.is_alive():
		await _knock_out(target)
	await get_tree().create_timer(0.35).timeout
	_message_panel.hide()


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


func _end(won: bool) -> void:
	_order_bar.hide()
	await _say(tr("BATTLE_VICTORY") if won else tr("BATTLE_DEFEAT"), END_DELAY)
	if won:
		await _give_rewards()
		await DialogueService.play(_victory_hint)
	await _leave_map()
	finished.emit(won)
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


# --- Mapa: rozstawienie i sprzątanie ---

## Bohater i potwór odskakują na miejsca walki, odwracają się do siebie, kamera staje między nimi.
func _arrange() -> void:
	var hero := _heroes[0]
	var monster := _monsters[0]
	var spots := BattleStage.spots(hero.cell, monster.cell, monster.footprint, _can_stand)
	hero.face(AmbushSpot.direction(spots[0], spots[1]))
	_actors[_enemies[0]].visual.flip_h = Grid.to_position(spots[0]).x < Grid.to_position(spots[1]).x
	_hop(_actors[_party[0]], spots[0])
	await _hop(_actors[_enemies[0]], spots[1])
	hero.place_at(spots[0])
	monster.cell = spots[1]
	var middle := (Grid.to_position(spots[0]) + Grid.to_position(spots[1])) / 2.0
	await _move_camera((middle - hero.global_position).round())


## Odskok postaci na kratkę `cell` z małym łukiem w górę.
func _hop(actor: BattleActor, cell: Vector2i) -> void:
	var target := Grid.to_position(cell)
	if actor.node.position == target:
		return
	var base_y: float = actor.visual.offset.y
	var arc := create_tween()
	arc.tween_property(actor.visual, "offset:y", base_y - HOP_HEIGHT, HOP_TIME / 2.0)
	arc.tween_property(actor.visual, "offset:y", base_y, HOP_TIME / 2.0)
	var move := create_tween()
	move.tween_property(actor.node, "position", target, HOP_TIME)
	await move.finished


## Po walce: kamera wraca do bohatera, postacie odzyskują zwykły wygląd, znaczniki znikają.
func _leave_map() -> void:
	for b: Battler in _actors:
		var actor: BattleActor = _actors[b]
		actor.visual.process_mode = Node.PROCESS_MODE_INHERIT
		if b.is_alive() or _party.has(b):
			actor.visual.modulate = Color.WHITE
			actor.visual.material = null
	await _move_camera(Vector2.ZERO)
	_fx_root.queue_free()


func _move_camera(offset: Vector2) -> void:
	if _camera == null:
		return
	var tween := create_tween()
	tween.tween_property(_camera, "offset", offset, CAMERA_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


# --- Efekty ---

## Kolor postaci na polu walki: potwór w całym pancerzu ma chłodny odcień.
func _base_color(battler: Battler) -> Color:
	return GUARD_TINT if battler.has_guard_up() else Color.WHITE


func _knock_out(battler: Battler) -> void:
	_tags[battler].refresh()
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
		_add_actor(_party[i], _heroes[i], true)
	for i in _enemies.size():
		_add_actor(_enemies[i], _monsters[i], false)
	_order_bar = TurnOrderBar.new()
	_order_bar.position = ORDER_POSITION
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


func _add_actor(battler: Battler, map_node: Node2D, in_party: bool) -> void:
	var actor := BattleActor.new(map_node)
	actor.visual.process_mode = Node.PROCESS_MODE_ALWAYS  # animacja spoczynku gra mimo pauzy świata
	_actors[battler] = actor
	var tag := BattlerTag.new()
	_fx_root.add_child(tag)
	tag.setup(battler, actor, in_party, not in_party)
	_tags[battler] = tag


## Odświeża paski, zamiary i wygląd pancerza.
func _refresh() -> void:
	for b: Battler in _tags:
		_tags[b].refresh()
	for e in _enemies:
		if e.is_alive():
			var visual: Node2D = _actors[e].visual
			visual.modulate = _base_color(e)
			visual.material = GUARD_SHEEN if e.has_guard_up() else null


func _show_order(current: Battler) -> void:
	var heads := {}
	for b: Battler in _actors:
		heads[b] = _actors[b].head()
	_order_bar.show_round(TurnOrder.round(_party, _enemies), heads, current)


## Punkt mapy na ekranie (warstwa walki rysuje w układzie ekranu).
func _to_screen(world_point: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * world_point


func _first_alive(list: Array[Battler]) -> Battler:
	for b in list:
		if b.is_alive():
			return b
	return null


func _random_alive(list: Array[Battler]) -> Battler:
	var alive := list.filter(func(b: Battler) -> bool: return b.is_alive())
	return alive[_rng.randi() % alive.size()]
