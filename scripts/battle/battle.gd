class_name Battle
extends CanvasLayer
## Ekran walki turowej w stylu klasycznych FF.
## Potwory po lewej, drużyna (do 4 bohaterów) w jednej kolumnie po prawej.
## Tura: każdy żywy bohater wybiera komendę (Attack, umiejętność za SP albo Equip), potem atakują potwory.
## Equip otwiera ekran ekwipunku; zmiana broni zużywa turę, wyjście bez zmiany wraca do komend.
## Potwór z pancerzem (Guard) odbija zwykłe ataki; cios rozbijający pancerz go rozbija, a pancerz
## po kilku rundach odrasta. Pierwsze odbicie może nauczyć bohatera takiego ciosu (BattlerStats.guard_lesson).
## Użycie: add_child(battle); battle.start(party, enemies); var won: bool = await battle.finished
## Pierwsza walka w grze może dostać podpowiedzi (dialogi): przed pierwszą komendą i po zwycięstwie.

signal finished(won: bool)

const MAX_PARTY := 4
const SCREEN := Vector2(480, 270)
const FIELD_HEIGHT := 190.0  # pole walki nad okienkami
const HORIZON_Y := 96.0
const PARTY_X := 384.0
const ENEMY_X := 112.0
const SLOT_SPACING := 36.0  # odstęp bohaterów w kolumnie (4 × 36 wokół SLOT_CENTER_Y mieści się w polu)
const SLOT_CENTER_Y := 136.0  # stopy środkowej postaci; nisko, żeby postać ok. 39 px nie wchodziła pod dialog u góry
const LUNGE := 10.0  # o ile atakujący wyskakuje do przodu
const SKILL_LUNGE := 22.0  # umiejętność: dłuższy wyskok
const ROW_HEIGHT := 16
const END_DELAY := 1.0
const MESSAGE_TIME := 1.2

const COLOR_BACK := Color("3e6b3a")  # tło lasu (tymczasowe, później grafika tła)
const COLOR_GROUND := Color("79a447")
const MAX_SKILL_ROWS := 4  # tyle umiejętności mieści się w okienku listy
const GUARD_TINT := Color(0.72, 0.85, 1.0)  # potwór w całym pancerzu jest chłodniejszy, „lśniący”
const GUARD_SHEEN := preload("res://data/materials/guard_sheen.tres")  # i przebiega po nim połysk

var _party: Array[Battler] = []
var _enemies: Array[Battler] = []
var _sprites := {}  # Battler -> Node2D (Sprite2D albo AnimatedSprite2D potwora)
var _party_rows := {}  # Battler -> Label
var _enemy_list: Label
var _commands: BattleCommandMenu
var _message_panel: Panel
var _message: Label
## Plecak drużyny (bronie do zmiany w walce); ustaw przed start(). null = bez komendy Equip.
var inventory: Inventory
var _intro_hint: Dialogue
var _victory_hint: Dialogue
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("battles")  # DialogueService pokazuje wtedy dialogi u góry, nad okienkami walki
	_rng.randomize()


## `intro_hint` i `victory_hint` (opcjonalne): podpowiedzi samouczka w pierwszej walce.
func start(party: Array[Battler], enemies: Array[Battler], intro_hint: Dialogue = null, victory_hint: Dialogue = null) -> void:
	assert(party.size() <= MAX_PARTY, "Drużyna może mieć najwyżej %d bohaterów" % MAX_PARTY)
	_party = party
	_enemies = enemies
	_intro_hint = intro_hint
	_victory_hint = victory_hint
	_build_field()
	_build_windows()
	_refresh()
	_run()


# --- Przebieg walki ---

func _run() -> void:
	var names := ", ".join(_enemies.map(func(e: Battler) -> String: return e.display_name()))
	await _say(tr("BATTLE_APPEARS") % names, 1.0)
	await DialogueService.play(_intro_hint)  # pusty = nic
	while true:
		await _regrow_guards()
		for member in _party:
			if not member.is_alive():
				continue
			var choice := await _choose_command(member)
			if choice[0] == BattleCommandMenu.CMD_EQUIP:
				await _say(tr("BATTLE_EQUIPS") % member.display_name(), MESSAGE_TIME)
			else:
				await _attack(member, _first_alive(_enemies), choice[1])
			if _first_alive(_enemies) == null:
				await _end(true)
				return
		for enemy in _enemies:
			if not enemy.is_alive():
				continue
			await _attack(enemy, _random_alive(_party))
			if _first_alive(_party) == null:
				await _end(false)
				return


## Gracz wybiera komendę dla `member`; zwraca [klucz komendy, umiejętność albo null].
## Equip wraca tu tylko wtedy, gdy bronią naprawdę zamieniono (inaczej menu komend otwiera się znowu).
func _choose_command(member: Battler) -> Array:
	var cursor_on := ""
	while true:
		_refresh(member)
		_commands.open(member, inventory != null, cursor_on)
		var choice: Array = await _commands.chosen
		if choice[0] != BattleCommandMenu.CMD_EQUIP or await _change_equipment(member):
			_refresh()
			return choice
		cursor_on = BattleCommandMenu.CMD_EQUIP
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
	var sprite: Node2D = _sprites[attacker]
	var forward := -1.0 if _party.has(attacker) else 1.0
	if skill:
		attacker.spend_sp(skill)
		_refresh()
		_say(tr("BATTLE_USES_SKILL") % [attacker.display_name(), tr(skill.display_name)])
	else:
		_say(tr("BATTLE_ATTACKS") % attacker.display_name())
	var lunge := create_tween()
	lunge.tween_property(sprite, "position:x", sprite.position.x + (SKILL_LUNGE if skill else LUNGE) * forward, 0.12)
	lunge.tween_property(sprite, "position:x", sprite.position.x, 0.12)
	await lunge.finished
	if target.guard and target.guard.blocks(skill):
		await _blocked(attacker, target)
		return
	if target.guard and target.guard.breaks(skill):
		target.guard.shatter()
		_say(tr("BATTLE_GUARD_BROKEN") % target.display_name())
	var damage := attacker.roll_damage(skill, _rng)
	target.take_damage(damage)
	_popup_number(_sprites[target], damage)
	await _flash(_sprites[target])
	_refresh()
	if not target.is_alive():
		await _knock_out(target)
	await get_tree().create_timer(0.35).timeout
	_message_panel.hide()


## Cios odbił się od pancerza (0 obrażeń); może to być lekcja nowego ciosu.
func _blocked(attacker: Battler, target: Battler) -> void:
	_popup_number(_sprites[target], 0)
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


func _end(won: bool) -> void:
	await _say(tr("BATTLE_VICTORY") if won else tr("BATTLE_DEFEAT"), END_DELAY)
	if won:
		await _give_rewards()
		await DialogueService.play(_victory_hint)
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


# --- Efekty ---

func _flash(sprite: Node2D) -> void:
	var base := sprite.modulate
	var tween := create_tween()
	for i in 2:
		tween.tween_property(sprite, "modulate", Color(base, 0.2), 0.06)
		tween.tween_property(sprite, "modulate", base, 0.06)
	await tween.finished


## Kolor postaci na polu walki: potwór w całym pancerzu ma chłodny odcień.
func _base_color(battler: Battler) -> Color:
	return GUARD_TINT if battler.has_guard_up() else Color.WHITE


func _knock_out(battler: Battler) -> void:
	var sprite: Node2D = _sprites[battler]
	var tween := create_tween()
	if _party.has(battler):
		tween.tween_property(sprite, "modulate", UiStyle.COLOR_DISABLED, 0.3)
	else:
		tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
	await tween.finished


func _popup_number(sprite: Node2D, value: int) -> void:
	var label := UiStyle.make_label(str(value))
	UiStyle.add_outline(label)
	label.position = sprite.position + Vector2(-6, -36)
	add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "position:y", label.position.y - 10, 0.4)
	tween.tween_interval(0.3)
	tween.tween_property(label, "modulate:a", 0.0, 0.2)
	tween.tween_callback(label.queue_free)


func _say(text: String, hold := 0.0) -> void:
	_message.text = text
	_message_panel.show()
	if hold > 0.0:
		await get_tree().create_timer(hold).timeout
		_message_panel.hide()


# --- Budowa ekranu ---

func _build_field() -> void:
	_add_rect(Rect2(0, 0, SCREEN.x, HORIZON_Y), COLOR_BACK)
	_add_rect(Rect2(0, HORIZON_Y, SCREEN.x, FIELD_HEIGHT - HORIZON_Y), COLOR_GROUND)
	_add_rect(Rect2(0, FIELD_HEIGHT, SCREEN.x, SCREEN.y - FIELD_HEIGHT), UiStyle.COLOR_OUTLINE)
	for i in _enemies.size():
		_add_sprite(_enemies[i], Vector2(ENEMY_X, _slot_y(i, _enemies.size())))
	for i in _party.size():
		_add_sprite(_party[i], Vector2(PARTY_X, _slot_y(i, _party.size())))


## Kolumna wyśrodkowana w pionie: 1 bohater w środku, 4 bohaterów co SLOT_SPACING.
func _slot_y(index: int, count: int) -> float:
	return SLOT_CENTER_Y + (index - (count - 1) / 2.0) * SLOT_SPACING


func _add_sprite(battler: Battler, pos: Vector2) -> void:
	var sprite := _make_sprite(battler.stats)
	sprite.position = pos
	add_child(sprite)
	Breathing.start(sprite, battler.stats.breathing)
	_sprites[battler] = sprite


## Potwór z klatkami animacji gra je (spoczynek w pętli), reszta stoi na jednej grafice; stopy na pozycji slotu.
func _make_sprite(stats: BattlerStats) -> Node2D:
	if stats.battle_frames:
		var animated := AnimatedSprite2D.new()
		animated.sprite_frames = stats.battle_frames
		MonsterLook.play_idle(animated, _rng)
		var height := stats.battle_frames.get_frame_texture(MonsterLook.IDLE, 0).get_height()
		animated.offset = Vector2(0, -height / 2.0)
		return animated
	var sprite := Sprite2D.new()
	sprite.texture = stats.battle_texture
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0)
	return sprite


func _build_windows() -> void:
	var top := FIELD_HEIGHT + 4
	var height := SCREEN.y - top - 4
	var enemy_panel := _make_panel(Rect2(4, top, 132, height))
	_enemy_list = UiStyle.make_label("")
	_enemy_list.position = Vector2(8, 4)
	enemy_panel.add_child(_enemy_list)

	_commands = BattleCommandMenu.new()
	add_child(_commands)
	_commands.build(Rect2(140, top, 88, height), Rect2(4, top, 224, height),
			Rect2(8, 6, SCREEN.x - 16, 22), MAX_SKILL_ROWS)

	var party_panel := _make_panel(Rect2(232, top, SCREEN.x - 236, height))
	for i in _party.size():
		var row := UiStyle.make_label("")
		row.position = Vector2(8, 4 + i * ROW_HEIGHT)
		party_panel.add_child(row)
		_party_rows[_party[i]] = row

	_message_panel = _make_panel(Rect2(SCREEN.x / 2 - 110, 6, 220, 22))
	_message = UiStyle.make_label("")
	_message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_message_panel.add_child(_message)
	_message_panel.hide()


## Odświeża okienka; `active` to bohater, który teraz wybiera komendę (żółty).
func _refresh(active: Battler = null) -> void:
	var lines := PackedStringArray()
	for e in _enemies:
		if e.is_alive():
			lines.append(e.display_name() + (" " + tr("BATTLE_GUARD_TAG") if e.has_guard_up() else ""))
			_sprites[e].modulate = _base_color(e)
			_sprites[e].material = GUARD_SHEEN if e.has_guard_up() else null
	_enemy_list.text = "\n".join(lines)
	for member: Battler in _party_rows:
		var row: Label = _party_rows[member]
		row.text = tr("BATTLE_PARTY_ROW") % [member.display_name(), member.level, member.hp, member.max_hp(), member.sp, member.max_sp()]
		var color := UiStyle.COLOR_HIGHLIGHT if member == active else (UiStyle.COLOR_TEXT if member.is_alive() else UiStyle.COLOR_DISABLED)
		row.add_theme_color_override("font_color", color)


func _make_panel(rect: Rect2) -> Panel:
	var panel := UiStyle.make_panel(rect)
	add_child(panel)
	return panel


func _add_rect(rect: Rect2, color: Color) -> void:
	var r := ColorRect.new()
	r.color = color
	r.position = rect.position
	r.size = rect.size
	add_child(r)


func _first_alive(list: Array[Battler]) -> Battler:
	for b in list:
		if b.is_alive():
			return b
	return null


func _random_alive(list: Array[Battler]) -> Battler:
	var alive := list.filter(func(b: Battler) -> bool: return b.is_alive())
	return alive[_rng.randi() % alive.size()]
