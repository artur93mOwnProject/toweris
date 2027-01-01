class_name PlateHint
extends Node2D
## Napis nad głową bohatera przy płytach korzeniowych: mówi, że klawisz akcji teraz postawi towarzysza
## na płycie albo go zawoła (PartnerRules.hint). Dodaje go Partner, więc działa tylko na mapach dla dwojga.

const TEXT := {PartnerRules.Hint.STAY: "PROMPT_STAY", PartnerRules.Hint.CALL: "PROMPT_CALL"}
const HEAD := 40.0  ## dół okienka tyle pikseli nad stopami
const PADDING := Vector2(5, 1)

var _partner: Partner
var _hero: Hero
var _panel: Panel
var _label: Label


func _init(partner: Partner, hero: Hero) -> void:
	_partner = partner
	_hero = hero
	z_index = QuestMarkerView.LAYER_ABOVE_MAP
	process_mode = Node.PROCESS_MODE_ALWAYS  # napis musi zniknąć także, gdy świat stoi (menu, dialog)


func _ready() -> void:
	_panel = UiStyle.make_panel(Rect2(Vector2.ZERO, Vector2(8, UiStyle.LINE_HEIGHT)))
	add_child(_panel)
	_label = UiStyle.make_label("")
	_label.position = PADDING
	_panel.add_child(_label)
	hide()


func _process(_delta: float) -> void:
	var hint := _current()
	visible = hint != PartnerRules.Hint.NONE
	if not visible:
		return
	var text := ControlNames.fill(tr(TEXT[hint]))
	if text != _label.text:
		_label.text = text
		_label.reset_size()
		_panel.size = Vector2(_label.size.x + PADDING.x * 2, UiStyle.LINE_HEIGHT + PADDING.y * 2)
	position = (_hero.position - Vector2(_panel.size.x / 2.0, HEAD + _panel.size.y)).round()


func _current() -> PartnerRules.Hint:
	if get_tree().paused or DialogueService.is_playing or Game.changing_map or _hero.is_moving() \
			or _partner.staged or not _partner.visible:
		return PartnerRules.Hint.NONE
	var ahead := _hero.cell + _hero.facing
	var plates := get_tree().get_nodes_in_group(RootPlate.GROUP).map(func(plate: RootPlate) -> Vector2i: return plate.cell)
	if not plates.has(ahead):
		for thing: Interactable in get_tree().get_nodes_in_group("interactables"):
			if thing.addressed_at(ahead):
				return PartnerRules.Hint.NONE  # klawisz akcji zajmie się tą rzeczą, nie zawołaniem
	return _partner.rules.hint(_hero.cell, ahead, plates)
