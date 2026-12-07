class_name SkillTreeMenu
extends CanvasLayer
## Ekran kwiatu umiejętności (z ekwipunku, poza walką): kwiat (SkillFlowerView) i opis wybranego miejsca.
## W lewo i w prawo kursor chodzi po umiejętnościach, a za ostatnią w płatku kwiat obraca się do sąsiedniego
## płatka (aktywny zawsze na górze); w górę i w dół zmienia pierścień (SkillTreeCursor). Enter na otwartym
## miejscu otwiera listę (SkillPickList): znana umiejętność, która pasuje do miejsca, albo puste miejsce.
## Wszystko, co stoi w kwiecie, jest w walce. R podnosi rangę za punkty rozwoju, Esc wraca (z listy do kwiatu).
## Zasady są w SkillTreeRules i SkillLoadout; tu tylko wyświetlanie i wejście.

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
var _cursor := SkillTreeCursor.new()
var _turn := 0.0  # docelowy obrót kwiatu (płatki, bez zawijania, żeby obrót szedł krótszą drogą)
var _turn_tween: Tween
var _message := ""  # odpowiedź na ostatnie R (np. za mało punktów)

var _view: SkillFlowerView
var _header: Label
var _info: Label
var _hint: Label
var _pick: SkillPickList


func open(user: Battler) -> void:
	_user = user
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if _pick.visible:
		_pick_input(event)
		return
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
		_open_pick()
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


## Lista wyboru dla wskazanego miejsca; zamknięty pierścień nic nie robi (opis mówi, kiedy się otworzy).
func _open_pick() -> void:
	_message = ""
	if not _view.is_open(_cursor.stage):
		return
	_pick.open(_user, Petal.ORDER[_cursor.petal], _cursor.stage, _current())
	_hint.text = tr("TREE_PICK_HINT")


func _pick_input(event: InputEvent) -> void:
	var step := MenuCursor.step_from(event)
	if step != 0:
		_pick.move(step)
	elif event.is_action_pressed("ui_accept"):
		_user.skills.place(Petal.ORDER[_cursor.petal], _cursor.stage, _cursor.side, _pick.current(),
				_user.bloom_stage)
		_close_pick()
	elif event.is_action_pressed("ui_cancel"):
		_close_pick()
	else:
		return
	get_viewport().set_input_as_handled()
	_refresh()


func _close_pick() -> void:
	_pick.hide()
	_hint.text = tr("TREE_HINT")


func _raise() -> void:
	var skill := _current()
	if skill == null:
		_message = ""
	elif SkillTreeRules.raise(_user, skill):
		_message = tr("TREE_RAISED") % _user.skills.rank(skill)
	elif SkillTreeRules.next_cost(_user, skill) > 0:
		_message = tr("TREE_NO_POINTS")
	else:
		_message = ""


func _current() -> Skill:
	return _user.skills.at(Petal.ORDER[_cursor.petal], _cursor.stage, _cursor.side)


func _refresh() -> void:
	_header.text = tr("TREE_HEADER") % [tr(STAGE_NAMES[_user.bloom_stage]), _user.skill_points]
	_view.selected = Vector3i(_cursor.petal, _cursor.stage, _cursor.side)
	_view.queue_redraw()
	_info.text = _info_text()


## Opis wybranego miejsca: nazwa, płatek i ranga, obrażenia i cechy, etap bloomu umiejętności, koszt
## następnej rangi i opis; wolne miejsce albo etap, na którym pierścień się otworzy.
func _info_text() -> String:
	var skill := _current()
	if skill == null:
		if _view.is_open(_cursor.stage):
			return tr("TREE_EMPTY") % tr(Petal.NAMES[Petal.ORDER[_cursor.petal]])
		return tr("TREE_LOCKED") % tr(STAGE_NAMES[_cursor.stage])
	var lines := PackedStringArray([tr(skill.display_name)])
	lines.append(tr("TREE_RANK") % [tr(Petal.NAMES[skill.petal]), _user.skills.rank(skill), SkillLoadout.MAX_RANK])
	for extra in [SkillInfo.damage_text(_user, skill), SkillInfo.traits_text(skill)]:
		if extra != "":
			lines.append(extra)
	lines.append(tr("TREE_STAGE") % tr(STAGE_NAMES[skill.stage]))
	var cost := SkillTreeRules.next_cost(_user, skill)
	lines.append(tr("TREE_NEXT_RANK") % cost if cost > 0 else tr("TREE_MAX_RANK"))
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
	_hint = UiStyle.make_label(tr("TREE_HINT"), UiStyle.COLOR_INK_DISABLED)
	_hint.position = Vector2(INFO.position.x, PANEL.size.y - PADDING.y - LINE - 4)
	main.add_child(_hint)
	_pick = SkillPickList.new(Rect2(PANEL.position + INFO.position, INFO.size))
	add_child(_pick)

