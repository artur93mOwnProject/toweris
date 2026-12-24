class_name SkillCard
extends Panel
## Karta umiejętności nad listą w walce: listek płatka, nazwa i koszt SP, zakres obrażeń i cechy
## (SkillInfo), pod spodem opis albo czerwony powód, dla którego nie da się jej teraz użyć.

const TOP := 30.0  ## górna krawędź karty (jak MessageBox)
const LEFT := 4.0  ## przy lewej krawędzi, żeby nie zasłaniać potworów i ich zamiarów (są po prawej)
const WIDTH := 280.0
const PADDING := Vector2(8, 4)
const LINE := 13.0  ## wysokość wiersza tekstu
const MARK_SPACE := 10.0  ## miejsce na listek płatka przed nazwą

var _mark: PetalMark
var _element: ElementMark  # za nazwą
var _name: Label
var _cost: Label
var _damage: Label
var _traits: Label
var _text: Label


func _init() -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style())
	var inner := WIDTH - PADDING.x * 2
	_mark = PetalMark.new()
	_mark.position = PADDING + Vector2(0, (LINE - PetalMark.SIZE.y) / 2.0)
	add_child(_mark)
	_name = _line(0, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.COLOR_INK_HIGHLIGHT)
	_name.position.x += MARK_SPACE
	_name.size.x -= MARK_SPACE
	_element = ElementMark.new()
	_element.position.y = PADDING.y + (LINE - ElementMark.SIZE.y) / 2.0
	add_child(_element)
	_cost = _line(0, HORIZONTAL_ALIGNMENT_RIGHT, UiStyle.COLOR_INK)
	_damage = _line(1, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.COLOR_INK)
	_traits = _line(2, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.COLOR_INK_NARRATION)  # własny wiersz: obok obrażeń się nie mieszczą
	_text = _line(3, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.COLOR_INK)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size.x = inner
	hide()


## Pokazuje kartę `skill` w rękach `user`; `missing` (klucz tłumaczenia albo "") zastępuje opis.
func show_skill(skill: Skill, user: Battler, missing := "") -> void:
	_mark.petal = skill.petal
	_name.text = tr(skill.display_name)
	_element.element = skill.element
	_element.position.x = ceilf(_name.position.x + _name.get_minimum_size().x + FlowerMenu.ELEMENT_GAP)
	_cost.text = tr("SKILL_COST") % skill.sp_cost
	_damage.text = SkillInfo.damage_text(user, skill)
	_traits.text = SkillInfo.traits_text(skill)
	_traits.add_theme_color_override("font_color", Element.INK_COLORS.get(skill.element, UiStyle.COLOR_INK_NARRATION))
	var row := 1
	for line: Label in [_damage, _traits]:  # puste wiersze się nie liczą
		line.visible = line.text != ""
		if line.visible:
			line.position.y = PADDING.y + row * LINE
			row += 1
	_text.position.y = PADDING.y + row * LINE
	_text.text = ""  # stary, dłuższy tekst rozepchnąłby Label przed policzeniem wysokości
	_text.size.y = 0
	_text.text = tr(missing) if missing != "" else tr(skill.description)
	_text.add_theme_color_override("font_color", UiStyle.COLOR_INK_HIGHLIGHT if missing != "" else UiStyle.COLOR_INK)
	position = Vector2(LEFT, TOP)
	size = Vector2(WIDTH, ceilf(_text.position.y + _text.get_minimum_size().y + PADDING.y))
	show()


func _line(row: int, align: HorizontalAlignment, color: Color) -> Label:
	var label := UiStyle.make_label("", color)
	label.horizontal_alignment = align
	label.position = PADDING + Vector2(0, row * LINE)
	label.size = Vector2(WIDTH - PADDING.x * 2, LINE)
	add_child(label)
	return label
