class_name SkillPickList
extends Panel
## Lista wyboru umiejętności do miejsca kwiatu (FlowerPage): pierwsza pozycja zostawia miejsce puste,
## dalej znane umiejętności, które pasują do miejsca (SkillLoadout.choices). Te, które już są w kwiecie,
## mają dopisek po prawej (wybranie przenosi je tutaj). Od razu pod listą opis wskazanej umiejętności (ScrollText).
## Tylko wyświetlanie; wejście przekazuje FlowerPage.

const ROWS := 5  ## tyle wierszy widać naraz, reszta po przewinięciu (ListScroll)
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const PADDING := Vector2(8, 6)
const INFO_GAP := 6.0  ## odstęp opisu od listy
const LIST_TOP := 16.0  ## pod tytułem
const ICON_SPACE := 20.0  ## miejsce na ikonę przed nazwą

var _user: Battler
var _choices: Array[Skill] = []  # null na początku = „zostaw puste”
var _cursor := MenuCursor.new()
var _scroll := ListScroll.new(ROWS)
var _title: Label
var _highlight: Panel
var _icons: Array[TextureRect] = []
var _rows: Array[Label] = []
var _tags: Array[Label] = []
var _info: ScrollText
var _more_up: Polygon2D
var _more_down: Polygon2D


func _init(rect: Rect2) -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style())
	position = rect.position
	size = rect.size
	_title = UiStyle.make_label("", UiStyle.COLOR_INK_HIGHLIGHT)
	_title.position = PADDING
	add_child(_title)
	_highlight = UiStyle.make_row_highlight(size.x - 8.0)
	_highlight.position.x = 4.0
	add_child(_highlight)
	for i in ROWS:
		var top := PADDING + Vector2(0, LIST_TOP + i * LINE_HEIGHT)
		var icon := TextureRect.new()
		icon.position = top + Vector2(0, 1)
		add_child(icon)
		_icons.append(icon)
		_rows.append(_label(top + Vector2(ICON_SPACE, 0), HORIZONTAL_ALIGNMENT_LEFT, UiStyle.COLOR_INK))
		_tags.append(_label(top, HORIZONTAL_ALIGNMENT_RIGHT, UiStyle.COLOR_INK_DISABLED))
	_info = ScrollText.new(_info_rect(ROWS), UiStyle.COLOR_INK_NARRATION)
	add_child(_info)
	_more_up = UiStyle.make_scroll_arrow(self, true)
	_more_down = UiStyle.make_scroll_arrow(self, false)
	hide()


## Otwiera listę dla miejsca na pierścieniu `ring` płatka `petal`; kursor na umiejętności, która już tam stoi.
func open(user: Battler, petal: Petal.Kind, ring: int, current: Skill) -> void:
	_user = user
	_choices = [null]
	_choices.append_array(user.skills.choices(petal, ring))
	_cursor.count = _choices.size()
	_cursor.index = maxi(_choices.find(current), 0)
	_title.text = tr("TREE_PICK_TITLE") % tr(Petal.NAMES[petal])
	_refresh()
	show()


func move(step: int) -> void:
	_cursor.move(step)
	_refresh()


## Wskazana pozycja: umiejętność albo null (zostaw puste).
func current() -> Skill:
	return _choices[_cursor.index]


func _refresh() -> void:
	_scroll.follow(_cursor.index, _choices.size())
	_more_up.visible = _scroll.more_above()
	_more_down.visible = _scroll.more_below(_choices.size())
	for i in ROWS:
		var index := _scroll.top + i
		var shown := index < _choices.size()
		_rows[i].visible = shown
		_icons[i].visible = shown
		_tags[i].visible = shown
		if not shown:
			continue
		var skill := _choices[index]
		var active := index == _cursor.index
		if active:
			_highlight.position.y = _rows[i].position.y
		_icons[i].texture = skill.icon if skill else null
		_rows[i].text = tr(skill.display_name) if skill else tr("TREE_PICK_EMPTY")
		UiStyle.paint_choice(_rows[i], active)
		_tags[i].text = tr("TREE_PICK_PLACED") if skill and _user.skills.is_prepared(skill) else ""
	_info.place(_info_rect(_scroll.shown(_choices.size())))
	_info.text = _info_text()


## Miejsce na opis: od końca listy o `rows` wierszach do dołu okienka.
func _info_rect(rows: int) -> Rect2:
	var top := PADDING.y + LIST_TOP + rows * LINE_HEIGHT + INFO_GAP
	return Rect2(PADDING.x, top, size.x - PADDING.x * 2, size.y - PADDING.y - top)


func _info_text() -> String:
	var skill := current()
	if skill == null:
		return tr("TREE_PICK_NONE") if _choices.size() == 1 else ""
	var lines := PackedStringArray()
	for extra in [SkillInfo.damage_text(_user, skill), SkillInfo.traits_text(skill), tr(skill.description)]:
		if extra != "":
			lines.append(extra)
	return "\n".join(lines)


func _label(at: Vector2, align: HorizontalAlignment, color: Color) -> Label:
	var label := UiStyle.make_label("", color)
	label.horizontal_alignment = align
	label.position = at
	label.size = Vector2(size.x - PADDING.x - at.x, LINE_HEIGHT)
	add_child(label)
	return label
