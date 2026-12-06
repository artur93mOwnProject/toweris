class_name SkillTreeMenu
extends CanvasLayer
## Ekran kwiatu umiejętności (z ekwipunku, poza walką): kwiat (SkillFlowerView) i opis wybranej umiejętności.
## Strzałki w lewo i w prawo zmieniają płatek, w górę i w dół miejsce w płatku, Enter podnosi rangę
## za punkty rozwoju, Esc wraca. Zasady są w SkillTreeRules; tu tylko wyświetlanie i wejście.

signal closed

const LAYER := 60  ## nad ekranem ekwipunku
const PANEL := Rect2(16, 12, 448, 246)
const FLOWER := Rect2(14, 30, 236, 210)  ## wewnątrz panelu
const INFO := Rect2(258, 30, 178, 186)  ## wewnątrz panelu
const PADDING := Vector2(8, 6)
const LINE := 13.0
const STAGE_NAMES := ["BLOOM_SEED", "BLOOM_SPROUT", "BLOOM_BUD", "BLOOM_BLOOM"]

var _user: Battler
var _tree: SkillTree
var _petal := 0  # indeks w Petal.ORDER
var _row := 0  # miejsce w płatku (SkillTree.petal_slots)
var _message := ""  # odpowiedź na ostatnie Enter (np. za mało punktów)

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
		_move_petal(-1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		_move_petal(1)
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_move_row(1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_move_row(-1)
	elif event.is_action_pressed("ui_accept"):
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


func _move_petal(step: int) -> void:
	_petal = posmod(_petal + step, Petal.ORDER.size())
	_row = clampi(_row, 0, maxi(_slots().size() - 1, 0))
	_message = ""


func _move_row(step: int) -> void:
	_row = posmod(_row + step, maxi(_slots().size(), 1))
	_message = ""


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


func _slots() -> Array[SkillTreeSlot]:
	return _tree.petal_slots(Petal.ORDER[_petal])


func _current() -> SkillTreeSlot:
	var slots := _slots()
	return slots[_row] if _row < slots.size() else null


func _refresh() -> void:
	_header.text = tr("TREE_HEADER") % [tr(STAGE_NAMES[_user.bloom_stage]), _user.skill_points]
	_view.selected = _current()
	_view.queue_redraw()
	_info.text = _info_text()


## Opis wybranego miejsca: nazwa, płatek i ranga, obrażenia i cechy, koszt następnej rangi albo skąd
## umiejętność wziąć, opis.
func _info_text() -> String:
	var slot := _current()
	if slot == null:
		return ""
	var skill := slot.skill
	var lines := PackedStringArray([tr(skill.display_name)])
	var rank := _user.skills.rank(skill)
	lines.append(tr("TREE_RANK") % [tr(Petal.NAMES[skill.petal]), rank, SkillLoadout.MAX_RANK])
	for extra in [SkillInfo.damage_text(_user, skill), SkillInfo.traits_text(skill)]:
		if extra != "":
			lines.append(extra)
	match SkillTreeRules.state(_user, slot):
		SkillTreeRules.State.KNOWN:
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
	_add_petal_names(main)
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


## Nazwy płatków za czubkami płatków, w ich kolorach.
func _add_petal_names(main: Control) -> void:
	for i in Petal.ORDER.size():
		var name_label := UiStyle.make_label(tr(Petal.NAMES[Petal.ORDER[i]]), Petal.COLORS[Petal.ORDER[i]])
		UiStyle.add_outline(name_label, 2)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.size = Vector2(60, LINE)
		var at := FLOWER.position + FLOWER.size / 2.0 + SkillFlowerView.petal_dir(i) * (SkillFlowerView.PETAL_TIP + 8)
		name_label.position = (at - name_label.size / 2.0).round()
		main.add_child(name_label)
