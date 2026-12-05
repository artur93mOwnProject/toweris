class_name Battle
extends CanvasLayer
## Walka turowa na mapie: prowadzi rundy i sekwencje ciosów. Reguły (koniec walki, cele, PD) są w BattleRules,
## a to, co dzieje się na mapie (wybiegnięcie na arenę, biegi, tło, kamera, powrót), w BattleStage. Na dole duży kwiat komend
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
const DASH_SPEED := 520.0  ## doskok do celu przy ataku
const DASH_GAP := 22.0  ## atakujący staje tyle pikseli przed celem
const SKILL_SHAKE := 2  ## umiejętność trzęsie kamerą (piksele)
const END_DELAY := 1.0
const MESSAGE_TIME := 1.2
const ORDER_TOP := 6.0
const CARD_MARGIN := Vector2(8, 6)  ## karty drużyny od prawego dolnego rogu

const GUARD_TINT := Color(0.72, 0.85, 1.0)  # potwór w całym pancerzu jest chłodniejszy, „lśniący”
const GUARD_SHEEN := preload("res://data/materials/guard_sheen.tres")  # i przebiega po nim połysk

## Plecak drużyny (bronie do zmiany w walce); ustaw przed start(). null = Przedmioty zamknięte.
var inventory: Inventory

var _party: Array[Battler] = []
var _enemies: Array[Battler] = []
var _can_flee := true
var _failed_flees := 0
var _tags := {}  # Battler (potwór) -> BattlerTag
var _cards := {}  # Battler (bohater) -> PartyCard
var _menu: FlowerMenu
var _order_bar: TurnOrderBar
var _message: MessageBox
var _stage: BattleStage  # postacie, arena, tło i kamera na mapie
var _effects: BattleEffects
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
	_can_flee = can_flee
	_stage = BattleStage.new()
	_stage.name = "Stage"
	add_child(_stage)
	_stage.place(world, heroes, monsters, can_stand)


## `intro_hint` i `victory_hint` (opcjonalne): podpowiedzi samouczka w pierwszej walce.
func start(party: Array[Battler], enemies: Array[Battler], intro_hint: Dialogue = null, victory_hint: Dialogue = null) -> void:
	assert(party.size() <= MAX_PARTY, "Drużyna może mieć najwyżej %d bohaterów" % MAX_PARTY)
	assert(_stage != null, "Najpierw stage_on() z postaciami z mapy")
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
	await _stage.enter()
	var names := ", ".join(_enemies.map(func(e: Battler) -> String: return e.display_name()))
	await _say(tr("BATTLE_APPEARS") % names, 1.0)
	await DialogueService.play(_intro_hint)  # pusty = nic
	while true:
		await _regrow_guards()
		for battler in TurnOrder.round(_party, _enemies):
			if not battler.is_alive():
				continue  # padł wcześniej w tej rundzie
			_show_turn(battler)
			if not _party.has(battler):
				await _attack(battler, BattleRules.enemy_target(_party, _rng))
			elif await _hero_turn(battler):
				await _end(Result.FLED)
				return
			var outcome := BattleRules.outcome(_party, _enemies)
			if outcome != BattleRules.Outcome.ONGOING:
				await _end(Result.WON if outcome == BattleRules.Outcome.WON else Result.LOST)
				return


## Tura bohatera: wybór w kwiecie i jego wykonanie; zwraca, czy drużyna uciekła.
func _hero_turn(member: Battler) -> bool:
	member.defending = false  # obrona trwa do następnej własnej tury
	var choice := await _choose_command(member)
	match choice[0]:
		FlowerMenu.CMD_EQUIP:
			await _say(tr("BATTLE_EQUIPS") % member.display_name(), MESSAGE_TIME)
		FlowerMenu.CMD_DEFEND:
			member.defend()
			_refresh()
			await _say(tr("BATTLE_DEFENDS") % member.display_name(), MESSAGE_TIME)
		FlowerMenu.CMD_FLEE:
			return await _try_flee()
		_:
			await _attack(member, BattleRules.hero_target(_enemies), choice[1])
	return false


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
	var victim := _stage.actor(target)
	var spot := _stage.actor(attacker).feet()
	var toward := (victim.feet() - spot).normalized()
	if skill:
		attacker.spend_sp(skill)
		_refresh()
		_say(tr("BATTLE_USES_SKILL") % [attacker.display_name(), tr(skill.display_name)])
	else:
		_say(tr("BATTLE_ATTACKS") % attacker.display_name())
	await _stage.run_to(attacker, victim.feet() - toward * DASH_GAP, DASH_SPEED)
	if target.guard and target.guard.blocks(skill):
		await _blocked(attacker, target, toward)
	else:
		await _strike(attacker, target, skill, toward)
	await _stage.run_to(attacker, spot, DASH_SPEED)
	_stage.face_opponents(attacker)
	_message.hide()


func _strike(attacker: Battler, target: Battler, skill: Skill, toward: Vector2) -> void:
	var victim := _stage.actor(target)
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
	_effects.number(_stage.actor(target), 0, BattleEffects.COLOR_BLOCKED)
	await _effects.hit(_stage.actor(target), toward, &"spark", false)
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
	_message.hide()
	for card: PartyCard in _cards.values():
		card.hide()
	for tag: BattlerTag in _tags.values():
		tag.hide()
	_menu.hide()
	await _stage.leave()
	finished.emit(result)
	queue_free()


## PD za wygraną dla tych, którzy dotrwali (BattleRules); awanse z komunikatem.
func _give_rewards() -> void:
	var xp := BattleRules.xp_reward(_enemies)
	if xp <= 0:
		return
	await _say(tr("BATTLE_XP_GAINED") % xp, MESSAGE_TIME)
	for member in BattleRules.rewarded(_party):
		if member.gain_xp(xp) > 0:
			_refresh()
			await _say(tr("BATTLE_LEVEL_UP") % [member.display_name(), member.level], MESSAGE_TIME)


# --- Efekty ---

## Kolor postaci na polu walki: potwór w całym pancerzu ma chłodny odcień.
func _base_color(battler: Battler) -> Color:
	return GUARD_TINT if battler.has_guard_up() else Color.WHITE


func _knock_out(battler: Battler) -> void:
	_refresh()
	if not _party.has(battler):
		await _effects.dissolve(_stage.actor(battler))  # potwór znika piksel po pikselu
		return
	var tween := create_tween()
	tween.tween_property(_stage.actor(battler).visual, "modulate", UiStyle.COLOR_DISABLED, 0.3)
	await tween.finished


func _say(text: String, hold := 0.0) -> void:
	_message.show_text(text)
	if hold > 0.0:
		await get_tree().create_timer(hold).timeout
		_message.hide()


# --- Budowa ---

func _build() -> void:
	_effects = BattleEffects.new()
	_stage.cast(_party, _enemies)
	_effects.fx_root = _stage.fx_root
	_effects.camera = _stage.camera
	add_child(_effects)
	for enemy in _enemies:
		var tag := BattlerTag.new()
		_stage.fx_root.add_child(tag)
		tag.setup(enemy, _stage.actor(enemy))
		_tags[enemy] = tag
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
	_message = MessageBox.new()
	add_child(_message)
	_refresh()


## Odświeża karty drużyny (`current` wybiera komendę), znaczniki potworów i wygląd pancerza.
func _refresh(current: Battler = null) -> void:
	for b: Battler in _cards:
		_cards[b].refresh(b == current)
	for b: Battler in _tags:
		_tags[b].refresh()
	for e in _enemies:
		if e.is_alive():
			var visual: Node2D = _stage.actor(e).visual
			visual.modulate = _base_color(e)
			visual.material = GUARD_SHEEN if e.has_guard_up() else null


func _show_turn(current: Battler) -> void:
	_order_bar.show_round(TurnOrder.round(_party, _enemies), _stage.heads(), current)
	_refresh(current if _party.has(current) else null)
