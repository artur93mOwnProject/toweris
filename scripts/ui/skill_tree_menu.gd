class_name SkillTreeMenu
extends CanvasLayer
## Ekran kwiatu umiejętności (z ekwipunku, poza walką): kwiat (SkillFlowerView) i opis wybranego miejsca.
## W lewo i w prawo kursor chodzi po umiejętnościach, a za ostatnią w płatku kwiat obraca się do sąsiedniego
## płatka (aktywny zawsze na górze); w górę i w dół zmienia pierścień (SkillTreeCursor). Enter bierze znaną
## umiejętność do walki albo ją odkłada (SkillLoadout.PER_PETAL na płatek), R podnosi rangę za punkty rozwoju,
## Esc wraca. Zasady są w SkillTreeRules i SkillLoadout; tu tylko wyświetlanie i wejście.

signal closed

const LAYER := 60  ## nad ekranem ekwipunku
const PANEL := Rect2(16, 12, 448, 246)
const FLOWER := Rect2(14, 30, 236, 210)  ## wewnątrz panelu
const INFO := Rect2(258, 30, 178, 186)  ## wewnątrz panelu
const PADDING := Vector2(8, 6)
const LINE := 13.0
const STAGE_NAMES := ["BLOOM_SEED", "BLOOM_SPROUT", "BLOOM_BUD", "BLOOM_BLOOM"]
const TURN_TIME := 0.25  ## obrót kwiatu o jeden płatek (sekundy)

var _user: Battler
var _tree: SkillTree
var _cursor := SkillTreeCursor.new()
var _turn := 0.0  # docelowy obrót kwiatu (płatki, bez zawijania, żeby obrót szedł krótszą drogą)
var _turn_tween: Tween
var _message := ""  # odpowiedź na ostatni Enter albo R (np. płatek pełny, za mało punktów)

var _view: SkillFlowerView
var _header: Label
var _info: Label


func open(user: Battler) -> void:
	_user = user
	_tree = user.stats.skill_tree
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		_move_side(-1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		_move_side(1)
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_cursor.move_ring(1)
		_message = ""
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_cursor.move_ring(-1)
		_message = ""
	elif event.is_action_pressed("ui_accept"):
		_toggle()
	elif event.is_action_pressed("rank_up"):
		_raise()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()
		queue_free()
		return
	else:
		return
	get_viewport().set_input_as_handled()
	_refresh()


func _move_side(step: int) -> void:
	_message = ""
	var spin := _cursor.move_side(step)
	if spin == 0:
		return
	_turn += spin
	if _turn_tween:
		_turn_tween.kill()
	_turn_tween = create_tween()
	_turn_tween.tween_property(_view, "turn", _turn, TURN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Bierze wskazaną znaną umiejętność do walki albo ją odkłada; pełny płatek mówi, co zrobić.
func _toggle() -> void:
	var slot := _current()
	if slot == null or not _user.skills.known.has(slot.skill):
		_message = ""
		return
	var skill := slot.skill
	if not _user.skills.toggle(skill):
		_message = tr("TREE_PETAL_FULL") % [SkillLoadout.PER_PETAL, tr(Petal.NAMES[skill.petal])]
	else:
		_message = tr("TREE_PREPARED" if _user.skills.is_prepared(skill) else "TREE_SET_ASIDE")


func _raise() -> void:
	var slot := _current()
	if slot == null:
		return
	if SkillTreeRules.raise(_user, slot.skill):
		_message = tr("TREE_RAISED") % _user.skills.rank(slot.skill)
	elif _user.skills.known.has(slot.skill) and SkillTreeRules.next_cost(_user, slot.skill) > 0:
		_message = tr("TREE_NO_POINTS")
	else:
		_message = ""


func _current() -> SkillTreeSlot:
	return _view.slot_at(_cursor.petal, _cursor.stage, _cursor.side)


func _refresh() -> void:
	_header.text = tr("TREE_HEADER") % [tr(STAGE_NAMES[_user.bloom_stage]), _user.skill_points]
	_view.selected = Vector3i(_cursor.petal, _cursor.stage, _cursor.side)
	_view.queue_redraw()
	_info.text = _info_text()


## Opis wybranego miejsca: nazwa, płatek i ranga, obrażenia i cechy, koszt następnej rangi albo skąd
## umiejętność wziąć, opis.
func _info_text() -> String:
	var slot := _current()
	if slot == null:  # pierścień bez umiejętności w danych: na razie tylko etap, na którym się otworzy
		return tr("TREE_LOCKED") % tr(STAGE_NAMES[_cursor.stage])
	var skill := slot.skill
	var lines := PackedStringArray([tr(skill.display_name)])
	var rank := _user.skills.rank(skill)
	lines.append(tr("TREE_RANK") % [tr(Petal.NAMES[skill.petal]), rank, SkillLoadout.MAX_RANK])
	for extra in [SkillInfo.damage_text(_user, skill), SkillInfo.traits_text(skill)]:
		if extra != "":
			lines.append(extra)
	match SkillTreeRules.state(_user, slot):
		SkillTreeRules.State.KNOWN:
			lines.append(tr("TREE_IN_BATTLE" if _user.skills.is_prepared(skill) else "TREE_NOT_IN_BATTLE"))
			var cost := SkillTreeRules.next_cost(_user, skill)
			lines.append(tr("TREE_NEXT_RANK") % cost if cost > 0 else tr("TREE_MAX_RANK"))
		SkillTreeRules.State.TEACHER:
			lines.append(tr("TREE_TEACHER"))
		_:
			lines.append(tr("TREE_LOCKED") % tr(STAGE_NAMES[slot.stage]))
	lines.append("")
	lines.append(_message if _message != "" else tr(skill.description))
	return "\n".join(lines)


func _build() -> void:
	var main := UiStyle.make_panel(PANEL, true)
	add_child(main)
	var title := UiStyle.make_label(tr("TREE_TITLE") % _user.display_name(), UiStyle.COLOR_INK_HIGHLIGHT)
	title.position = PADDING
	main.add_child(title)
	_header = UiStyle.make_label("")
	_header.position = Vector2(INFO.position.x, PADDING.y)  # nad opisem, z dala od nazw płatków
	main.add_child(_header)
	_view = SkillFlowerView.new()
	_view.user = _user
	_view.tree = _tree
	_view.position = FLOWER.position
	_view.size = FLOWER.size
	main.add_child(_view)
	var info_panel := UiStyle.make_panel(Rect2(PANEL.position + INFO.position, INFO.size))
	add_child(info_panel)
	_info = UiStyle.make_label("", UiStyle.COLOR_INK)
	_info.position = PADDING
	_info.size = INFO.size - PADDING * 2
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_panel.add_child(_info)
	var hint := UiStyle.make_label(tr("TREE_HINT"), UiStyle.COLOR_INK_DISABLED)
	hint.position = Vector2(INFO.position.x, PANEL.size.y - PADDING.y - LINE - 4)
	main.add_child(hint)

