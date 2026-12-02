class_name Battle
extends CanvasLayer
## Ekran walki turowej w stylu klasycznych FF.
## Potwory po lewej, drużyna (do 4 bohaterów) w jednej kolumnie po prawej.
## Tura: każdy żywy bohater wybiera komendę, potem atakują potwory.
## Użycie: add_child(battle); battle.start(party, enemies); var won: bool = await battle.finished

signal finished(won: bool)

const MAX_PARTY := 4
const SCREEN := Vector2(480, 270)
const FIELD_HEIGHT := 190.0  # pole walki nad okienkami
const HORIZON_Y := 96.0
const PARTY_X := 384.0
const ENEMY_X := 112.0
const SLOT_SPACING := 40.0  # odstęp bohaterów w kolumnie (4 × 40 mieści się w polu)
const LUNGE := 10.0  # o ile atakujący wyskakuje do przodu
const ROW_HEIGHT := 16
const FONT_SIZE := 10
const END_DELAY := 1.0
const MESSAGE_TIME := 1.2

const COLOR_BACK := Color("3e6b3a")  # tło lasu (tymczasowe, później grafika tła)
const COLOR_GROUND := Color("79a447")
const COLOR_WINDOW := Color("1d2f8a")
const COLOR_BORDER := Color("e8ecff")
const COLOR_TEXT := Color.WHITE
const COLOR_ACTIVE := Color("ffe066")
const COLOR_KO := Color("9aa0b5")
const COMMANDS := ["CMD_ATTACK"]  # klucze z locale/translations.csv

var _party: Array[Battler] = []
var _enemies: Array[Battler] = []
var _sprites := {}  # Battler -> Sprite2D
var _party_rows := {}  # Battler -> Label
var _enemy_list: Label
var _command_panel: Panel
var _message_panel: Panel
var _message: Label
var _waiting_command := false
var _rng := RandomNumberGenerator.new()

signal _command_chosen(index: int)


func _ready() -> void:
	_rng.randomize()


func start(party: Array[Battler], enemies: Array[Battler]) -> void:
	assert(party.size() <= MAX_PARTY, "Drużyna może mieć najwyżej %d bohaterów" % MAX_PARTY)
	_party = party
	_enemies = enemies
	_build_field()
	_build_windows()
	_refresh()
	_run()


func _unhandled_input(event: InputEvent) -> void:
	if _waiting_command and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_waiting_command = false
		_command_chosen.emit(0)  # na razie jedyna komenda: Atak


# --- Przebieg walki ---

func _run() -> void:
	var names := ", ".join(_enemies.map(func(e: Battler) -> String: return e.display_name()))
	await _say(tr("BATTLE_APPEARS") % names, 1.0)
	while true:
		for member in _party:
			if not member.is_alive():
				continue
			await _choose_command(member)
			await _attack(member, _first_alive(_enemies))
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


func _choose_command(member: Battler) -> void:
	_refresh(member)
	_command_panel.show()
	_waiting_command = true
	await _command_chosen
	_command_panel.hide()
	_refresh()


func _attack(attacker: Battler, target: Battler) -> void:
	var sprite: Sprite2D = _sprites[attacker]
	var forward := -1.0 if _party.has(attacker) else 1.0
	_say(tr("BATTLE_ATTACKS") % attacker.display_name())
	var lunge := create_tween()
	lunge.tween_property(sprite, "position:x", sprite.position.x + LUNGE * forward, 0.12)
	lunge.tween_property(sprite, "position:x", sprite.position.x, 0.12)
	await lunge.finished
	var damage := attacker.roll_attack(_rng)
	target.take_damage(damage)
	_popup_number(_sprites[target], damage)
	await _flash(_sprites[target])
	_refresh()
	if not target.is_alive():
		await _knock_out(target)
	await get_tree().create_timer(0.35).timeout
	_message_panel.hide()


func _end(won: bool) -> void:
	await _say(tr("BATTLE_VICTORY") if won else tr("BATTLE_DEFEAT"), END_DELAY)
	if won:
		await _give_rewards()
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

func _flash(sprite: Sprite2D) -> void:
	var tween := create_tween()
	for i in 2:
		tween.tween_property(sprite, "modulate", Color(1, 1, 1, 0.2), 0.06)
		tween.tween_property(sprite, "modulate", Color.WHITE, 0.06)
	await tween.finished


func _knock_out(battler: Battler) -> void:
	var sprite: Sprite2D = _sprites[battler]
	var tween := create_tween()
	if _party.has(battler):
		tween.tween_property(sprite, "modulate", COLOR_KO, 0.3)
	else:
		tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
	await tween.finished


func _popup_number(sprite: Sprite2D, value: int) -> void:
	var label := _make_label(str(value), COLOR_TEXT)
	label.add_theme_color_override("font_outline_color", Color("101830"))
	label.add_theme_constant_override("outline_size", 4)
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
	_add_rect(Rect2(0, FIELD_HEIGHT, SCREEN.x, SCREEN.y - FIELD_HEIGHT), Color("101830"))
	for i in _enemies.size():
		_add_sprite(_enemies[i], Vector2(ENEMY_X, _slot_y(i, _enemies.size())))
	for i in _party.size():
		_add_sprite(_party[i], Vector2(PARTY_X, _slot_y(i, _party.size())))


## Kolumna wyśrodkowana w pionie: 1 bohater w środku, 4 bohaterów co SLOT_SPACING.
func _slot_y(index: int, count: int) -> float:
	var center := FIELD_HEIGHT / 2.0 + 20.0
	return center + (index - (count - 1) / 2.0) * SLOT_SPACING


func _add_sprite(battler: Battler, pos: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = battler.stats.battle_texture
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0)  # stopy na pozycji slotu
	sprite.position = pos
	add_child(sprite)
	_sprites[battler] = sprite


func _build_windows() -> void:
	var top := FIELD_HEIGHT + 4
	var height := SCREEN.y - top - 4
	var enemy_panel := _make_panel(Rect2(4, top, 148, height))
	_enemy_list = _make_label("", COLOR_TEXT)
	_enemy_list.position = Vector2(8, 4)
	enemy_panel.add_child(_enemy_list)

	_command_panel = _make_panel(Rect2(156, top, 72, height))
	for i in COMMANDS.size():
		var cmd := _make_label(("> " if i == 0 else "  ") + tr(COMMANDS[i]), COLOR_TEXT)
		cmd.position = Vector2(8, 4 + i * ROW_HEIGHT)
		_command_panel.add_child(cmd)
	_command_panel.hide()

	var party_panel := _make_panel(Rect2(232, top, SCREEN.x - 236, height))
	for i in _party.size():
		var row := _make_label("", COLOR_TEXT)
		row.position = Vector2(8, 4 + i * ROW_HEIGHT)
		party_panel.add_child(row)
		_party_rows[_party[i]] = row

	_message_panel = _make_panel(Rect2(SCREEN.x / 2 - 110, 6, 220, 22))
	_message = _make_label("", COLOR_TEXT)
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
			lines.append(e.display_name())
	_enemy_list.text = "\n".join(lines)
	for member: Battler in _party_rows:
		var row: Label = _party_rows[member]
		row.text = tr("BATTLE_PARTY_ROW") % [member.display_name(), member.level, member.hp, member.max_hp()]
		var color := COLOR_ACTIVE if member == active else (COLOR_TEXT if member.is_alive() else COLOR_KO)
		row.add_theme_color_override("font_color", color)


func _make_panel(rect: Rect2) -> Panel:
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_WINDOW
	style.border_color = COLOR_BORDER
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", style)
	panel.position = rect.position
	panel.size = rect.size
	add_child(panel)
	return panel


func _make_label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label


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
