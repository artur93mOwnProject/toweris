class_name FlowerPage
extends MenuPage
## Zakładka Kwiat: kwiat umiejętności (SkillFlowerView) i opis wybranego miejsca.
## W lewo i w prawo kursor chodzi po umiejętnościach, a za ostatnią w płatku kwiat obraca się do sąsiedniego
## płatka (aktywny zawsze na górze); w górę i w dół zmienia pierścień (SkillTreeCursor). Enter na otwartym
## miejscu otwiera listę (SkillPickList): znana umiejętność, która pasuje do miejsca, albo puste miejsce.
## Wszystko, co stoi w kwiecie, jest w walce. R podnosi rangę za punkty rozwoju, Esc wraca z listy do kwiatu.
## Przy kilku osobach C przełącza postać.
## Zasady są w SkillTreeRules i SkillLoadout; tu tylko wyświetlanie i wejście.

const FLOWER := Rect2(14, 10, 236, 204)
const INFO := Rect2(264, 20, 188, 192)
const STAGE_NAMES := ["BLOOM_SEED", "BLOOM_SPROUT", "BLOOM_BUD", "BLOOM_BLOOM"]
const TURN_TIME := 0.25  ## obrót kwiatu o jeden płatek (sekundy)

var _picker: PartyPicker
var _user: Battler
var _cursor := SkillTreeCursor.new()
var _turn := 0.0  # docelowy obrót kwiatu (płatki, bez zawijania, żeby obrót szedł krótszą drogą)
var _turn_tween: Tween
var _message := ""  # odpowiedź na ostatnie R (np. za mało punktów)

var _view: SkillFlowerView
var _header: Label
var _card: DetailCard
var _pick: SkillPickList


func _init(party: Array[Battler]) -> void:
	_picker = PartyPicker.new(party)
	_user = _picker.current()


func _ready() -> void:
	_build()
	_refresh()


func handle(event: InputEvent) -> bool:
	if _pick.visible:
		return _pick_input(event)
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
	elif event.is_action_pressed("rank_up"):  # na padzie to też „poprzednia postać”, więc postać zmienia tylko „następna”
		_raise()
	elif event.is_action_pressed("party_next") and _picker.step(1):
		_show_user()
	else:
		return false
	_refresh()
	return true


func is_busy() -> bool:
	return _pick.visible


func hint() -> String:
	if _pick.visible:
		return ControlNames.fill(tr("TREE_PICK_HINT"))
	return ControlNames.fill(tr("TREE_HINT_PARTY")) if _picker.can_switch() else ControlNames.fill(tr("TREE_HINT"))


## Kwiat następnej postaci z drużyny.
func _show_user() -> void:
	_user = _picker.current()
	_view.user = _user
	_message = ""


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


func _pick_input(event: InputEvent) -> bool:
	var step := MenuCursor.step_from(event)
	if step != 0:
		_pick.move(step)
	elif event.is_action_pressed("ui_accept"):
		_user.skills.place(Petal.ORDER[_cursor.petal], _cursor.stage, _cursor.side, _pick.current(),
				_user.bloom_stage)
		_pick.hide()
	elif event.is_action_pressed("ui_cancel"):
		_pick.hide()
	else:
		return false
	_refresh()
	return true


func _raise() -> void:
	var skill := _current()
	if skill == null:
		_message = ""
	elif SkillTreeRules.raise(_user, skill):
		Sound.play(&"level_up")
		add_child(PetalBurst.new(_card.icon_center() - global_position, Petal.COLORS[skill.petal]))
		_message = tr("TREE_RAISED") % _user.skills.rank(skill)
	elif SkillTreeRules.next_cost(_user, skill) > 0:
		_message = tr("TREE_NO_POINTS")
	else:
		_message = ""


func _current() -> Skill:
	return _user.skills.at(Petal.ORDER[_cursor.petal], _cursor.stage, _cursor.side)


func _refresh() -> void:
	_header.text = tr("TREE_HEADER") % [tr(STAGE_NAMES[_user.bloom_stage]), _user.skill_points]
	if _picker.can_switch():
		_header.text = "%s   %s" % [_user.display_name(), _header.text]
	_view.selected = Vector3i(_cursor.petal, _cursor.stage, _cursor.side)
	_view.queue_redraw()
	_show_card()


## Karta wybranego miejsca: ikona, nazwa, płatek i ranga, niżej obrażenia, cechy, koszt następnej rangi i opis;
## dla wolnego miejsca albo zamkniętego pierścienia: co tu wejdzie i kiedy.
func _show_card() -> void:
	var skill := _current()
	var petal := Petal.ORDER[_cursor.petal]
	var petal_name := tr(Petal.NAMES[petal])
	var stage_name := tr(STAGE_NAMES[_cursor.stage])
	if skill == null:
		_card.show_entry(null, petal_name, tr("TREE_STAGE") % stage_name, Petal.COLORS[petal], _empty_text(petal_name, stage_name))
		return
	var lines := PackedStringArray()
	for extra in [SkillInfo.damage_text(_user, skill), SkillInfo.traits_text(skill), tr("SKILL_COST") % skill.sp_cost]:
		if extra != "":
			lines.append(extra)
	lines.append(tr(skill.description))
	var cost := SkillTreeRules.next_cost(_user, skill)
	lines.append(tr("TREE_NEXT_RANK") % cost if cost > 0 else tr("TREE_MAX_RANK"))
	if _message != "":
		lines.insert(0, _message)
	var rank := tr("TREE_RANK") % [petal_name, _user.skills.rank(skill), SkillLoadout.MAX_RANK]
	_card.show_entry(skill.icon, tr(skill.display_name), rank, Petal.COLORS[petal], "\n".join(lines))


func _empty_text(petal_name: String, stage_name: String) -> String:
	if not _view.is_open(_cursor.stage):
		var locked := tr("TREE_LOCKED") % stage_name
		return tr("TREE_SPECIAL") % petal_name + "\n" + locked if _cursor.stage == SkillLoadout.SPECIAL_RING else locked
	if _cursor.stage == SkillLoadout.SPECIAL_RING:
		return tr("TREE_SPECIAL") % petal_name + "\n" + ControlNames.fill(tr("TREE_SPECIAL_OPEN"))
	return ControlNames.fill(tr("TREE_EMPTY")) % petal_name


func _build() -> void:
	_header = UiStyle.make_label("")
	_header.position = Vector2(INFO.position.x, INFO.position.y - UiStyle.LINE_HEIGHT)  # nad opisem, z dala od nazw płatków
	_header.size.x = INFO.size.x
	_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_header.grow_horizontal = Control.GROW_DIRECTION_BEGIN  # z imieniem jest dłuższy: rośnie w lewo, nie na ramkę
	add_child(_header)
	_view = SkillFlowerView.new()
	_view.user = _user
	_view.position = FLOWER.position
	_view.size = FLOWER.size
	add_child(_view)
	_card = DetailCard.new(INFO)
	add_child(_card)
	_pick = SkillPickList.new(INFO)
	add_child(_pick)
