class_name StripedPanel
extends Control
## Tło tabelki w menu: ciemniejszy papier z cienką ramką i co drugim wierszem mocniej podbarwionym.

const FILL_FADE := 0.35
const STRIPE := 0.5

var _first_row: float
var _row_height: float
var _rows: int


## `first_row` to górna krawędź pierwszego wiersza względem panelu.
func _init(rect: Rect2, rows: int, row_height := UiStyle.LINE_HEIGHT, first_row := 1.0) -> void:
	position = rect.position
	size = rect.size
	_rows = rows
	_row_height = row_height
	_first_row = first_row


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.COLOR_ROW.lerp(UiStyle.COLOR_WINDOW, FILL_FADE))
	for i in range(0, _rows, 2):
		draw_rect(Rect2(1, _first_row + i * _row_height, size.x - 2, _row_height), Color(UiStyle.COLOR_ROW, STRIPE))
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.COLOR_INK_DISABLED, false, 1.0)
