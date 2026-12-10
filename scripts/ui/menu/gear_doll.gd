class_name GearDoll
extends Control
## Prawa połowa zakładki Ekwipunek: kontur postaci i ramki na rzeczy rozłożone jak w GearSlotGrid
## (jak w Diablo). W ramce ikona założonej rzeczy; wybrana ramka ma czerwony brzeg. Tylko rysuje.

const CELL := Vector2(60, 54)  ## odstęp środków ramek
const BOX := 28.0
const ICON_ROOM := 24.0  ## ikona powiększana całkowicie, póki mieści się w tylu pikselach
const OUTLINE_WIDTH := 3.0
const OUTLINE_COLOR := Color(UiStyle.COLOR_INK_DISABLED, 0.6)
const BOX_FILL := Color(UiStyle.COLOR_INK_DISABLED, 0.25)

var _equipment: Equipment
var _selected := Item.Slot.WEAPON


func show_gear(equipment: Equipment, selected: Item.Slot) -> void:
	_equipment = equipment
	_selected = selected
	queue_redraw()


## Prostokąt ramki miejsca `slot` we współrzędnych tej kontrolki (do ustawienia okienka wyboru).
func box_rect(slot: Item.Slot) -> Rect2:
	var center := _cell_center(GearSlotGrid.cell_of(slot))
	return Rect2((center - Vector2(BOX, BOX) / 2.0).floor(), Vector2(BOX, BOX))


func _draw() -> void:
	_draw_outline()
	for slot in Equipment.SLOTS:
		var rect := box_rect(slot)
		draw_rect(rect, BOX_FILL)
		var active := slot == _selected
		draw_rect(rect, UiStyle.COLOR_INK_HIGHLIGHT if active else UiStyle.COLOR_INK_DISABLED, false, 2.0 if active else 1.0)
		var item := _equipment.item_in(slot) if _equipment else null
		if item and item.icon:
			_draw_icon(item.icon, rect)


## Ikona na środku ramki w całkowitej skali (pixel art bez rozmycia).
func _draw_icon(icon: Texture2D, rect: Rect2) -> void:
	var size := icon.get_size()
	var zoom := maxf(1.0, floorf(ICON_ROOM / maxf(size.x, size.y)))
	var drawn := size * zoom
	draw_texture_rect(icon, Rect2((rect.get_center() - drawn / 2.0).floor(), drawn), false)


## Prosty kontur człowieka pod ramkami: głowa, tułów, ręce do broni i tarczy, nogi do butów.
func _draw_outline() -> void:
	var head := _cell_center(Vector2i(1, 0))
	var chest := _cell_center(Vector2i(1, 1))
	var feet := _cell_center(Vector2i(1, 2))
	var shoulder_y := head.y + CELL.y * 0.45
	var hip_y := chest.y + CELL.y * 0.45
	draw_arc(head, BOX * 0.7, 0.0, TAU, 24, OUTLINE_COLOR, OUTLINE_WIDTH)
	draw_rect(Rect2(chest.x - 22, shoulder_y, 44, hip_y - shoulder_y), OUTLINE_COLOR, false, OUTLINE_WIDTH)
	for side in [-1.0, 1.0]:
		var hand := _cell_center(Vector2i(1 + int(side), 1))
		draw_line(Vector2(chest.x + side * 22, shoulder_y + 2), hand, OUTLINE_COLOR, OUTLINE_WIDTH)
		draw_line(Vector2(chest.x + side * 10, hip_y), Vector2(feet.x + side * 12, feet.y), OUTLINE_COLOR, OUTLINE_WIDTH)


func _cell_center(cell: Vector2i) -> Vector2:
	var grid := CELL * Vector2(GearSlotGrid.COLUMNS, GearSlotGrid.ROWS)
	var origin := ((size - grid) / 2.0).floor()
	return origin + CELL * (Vector2(cell) + Vector2(0.5, 0.5))
