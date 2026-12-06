class_name SkillPreparePanel
extends Panel
## Lista poznanych umiejętności na ekranie postaci (poza walką): Enter przygotowuje albo odkłada
## umiejętność (najwyżej SkillLoadout.PER_PETAL w każdym płatku). Przygotowane mają pełny listek płatka, odłożone
## wyblakłe. Zasady są w SkillLoadout; tu tylko wyświetlanie. Wejście przekazuje EquipmentMenu.

const ROWS := 8  ## tyle wierszy widać naraz, reszta po przewinięciu (ListScroll)
const LINE_HEIGHT := 14.0
const PADDING := Vector2(8, 6)
const MARK_SPACE := 10.0  ## miejsce na listek płatka przed nazwą
const OFF := Color(1, 1, 1, 0.35)  ## listek odłożonej umiejętności
const CURSOR := "> "
const NO_CURSOR := "  "

var _user: Battler
var _cursor := MenuCursor.new()
var _scroll := ListScroll.new(ROWS)
var _rows: Array[Label] = []
var _costs: Array[Label] = []
var _marks: Array[PetalMark] = []
var _more_up: Polygon2D
var _more_down: Polygon2D
var _full_warning := false  # ostatnie Enter nie zadziałało, bo płatek jest pełny


func _init(rect: Rect2) -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style())
	position = rect.position
	size = rect.size
	for i in ROWS:
		var top := PADDING + Vector2(0, i * LINE_HEIGHT)
		var mark := PetalMark.new()
		mark.position = top + Vector2(0, (LINE_HEIGHT - PetalMark.SIZE.y) / 2.0 - 1)
		add_child(mark)
		_marks.append(mark)
		_rows.append(_label(top + Vector2(MARK_SPACE, 0), HORIZONTAL_ALIGNMENT_LEFT))
		_costs.append(_label(top, HORIZONTAL_ALIGNMENT_RIGHT))
	_more_up = UiStyle.make_scroll_arrow(self, true)
	_more_down = UiStyle.make_scroll_arrow(self, false)
	hide()


func open(user: Battler) -> void:
	_user = user
	_cursor.index = 0
	_cursor.count = user.skills.known.size()
	_full_warning = false
	_refresh()
	show()


func move(step: int) -> void:
	_cursor.move(step)
	_full_warning = false
	_refresh()


## Enter na wskazanej umiejętności: przygotowuje albo odkłada.
func toggle() -> void:
	var skill := current()
	if skill:
		_full_warning = not _user.skills.toggle(skill)
		_refresh()


func current() -> Skill:
	var known := _user.skills.known
	return known[_cursor.index] if _cursor.index < known.size() else null


## Opis do okienka na dole ekranu: obrażenia, cechy i opis albo ostrzeżenie o pełnym zestawie.
func info_text() -> String:
	var skill := current()
	if skill == null:
		return tr("SKILL_PREPARE_EMPTY")
	if _full_warning:
		return tr("SKILL_PREPARE_FULL") % [SkillLoadout.PER_PETAL, tr(Petal.NAMES[skill.petal])]
	var header := "   ".join(PackedStringArray([SkillInfo.damage_text(_user, skill), SkillInfo.traits_text(skill)]))
	return "%s\n%s" % [header.strip_edges(), tr(skill.description)]


func _refresh() -> void:
	var known := _user.skills.known
	_scroll.follow(_cursor.index, known.size())
	_more_up.visible = _scroll.more_above()
	_more_down.visible = _scroll.more_below(known.size())
	for i in ROWS:
		var index := _scroll.top + i
		var shown := index < known.size()
		_rows[i].visible = shown
		_costs[i].visible = shown
		_marks[i].visible = shown
		if not shown:
			continue
		var skill := known[index]
		var on := _user.skills.is_prepared(skill)
		var active := index == _cursor.index
		_marks[i].petal = skill.petal
		_marks[i].modulate = Color.WHITE if on else OFF
		_rows[i].text = (CURSOR if active else NO_CURSOR) + tr(skill.display_name)
		UiStyle.paint_choice(_rows[i], active, on or active)
		_costs[i].text = tr("SKILL_COST") % skill.sp_cost
		UiStyle.paint_choice(_costs[i], false, on)


func _label(at: Vector2, align: HorizontalAlignment) -> Label:
	var label := UiStyle.make_label("")
	label.horizontal_alignment = align
	label.position = at
	label.size = Vector2(size.x - PADDING.x * 2 - (at.x - PADDING.x), LINE_HEIGHT)
	add_child(label)
	return label
