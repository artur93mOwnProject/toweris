class_name ControlsSheet
extends Control
## Ściąga ze sterowania: co robi gra, klawisz i przycisk pada. Nazwy bierze z ControlNames.

const COLUMNS: Array[float] = [0.0, 176.0, 322.0]
const HEADERS: Array[String] = ["CONTROLS_ACTION", "CONTROLS_KEYBOARD", "CONTROLS_PAD"]
## [klucz opisu, nazwa w ControlNames]
const ROWS: Array[Array] = [
	["CONTROLS_MOVE", "move"], ["CONTROLS_ACCEPT", "accept"], ["CONTROLS_MENU", "cancel"], ["CONTROLS_TABS", "tabs"],
	["CONTROLS_MAP", "map"], ["CONTROLS_CRUX", "crux"], ["CONTROLS_RANK", "rank"], ["CONTROLS_FLEE", "flee"],
	["CONTROLS_SPEED", "speed"], ["CONTROLS_SLOW", "slow"], ["CONTROLS_SCREEN", "screen"],
]
const TABLE := Rect2(-6, UiStyle.LINE_HEIGHT - 1.0, 440, UiStyle.LINE_HEIGHT * 11 + 2.0)  ## tło pod wierszami
const HEIGHT := UiStyle.LINE_HEIGHT * 12


func _ready() -> void:
	add_child(StripedPanel.new(TABLE, ROWS.size()))
	for column in COLUMNS.size():
		_add(tr(HEADERS[column]), column, 0, UiStyle.COLOR_INK_HIGHLIGHT)
	for i in ROWS.size():
		var control: String = ROWS[i][1]
		_add(tr(ROWS[i][0]), 0, i + 1, UiStyle.COLOR_INK)
		_add(tr(ControlNames.KEYBOARD[control]), 1, i + 1, UiStyle.COLOR_INK_NARRATION)
		_add(tr(ControlNames.PAD[control]), 2, i + 1, UiStyle.COLOR_INK_NARRATION)


func _add(text: String, column: int, line: int, color: Color) -> void:
	var label := UiStyle.make_label(text, color)
	label.position = Vector2(COLUMNS[column], UiStyle.LINE_HEIGHT * line)
	add_child(label)
