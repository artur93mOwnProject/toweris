class_name GearDoll
extends Control
## Prawa połowa zakładki Ekwipunek: wyblakła sylwetka człowieka z zaciśniętymi dłońmi i ramki na rzeczy
## ułożone na częściach ciała (jak w Diablo): hełm na głowie, zbroja na klatce, broń i tarcza w dłoniach,
## jedna ramka na obie nogi. Obok postaci po prawej wyblakły liść z ramką na przypinkę do szala (Liść
## Hanataki, później kwiaty i odznaki). W ramce ikona założonej rzeczy; wybrana ramka ma czerwony brzeg.
## Tylko rysuje; kolejność skoków kursora jest w GearSlotGrid.

const SILHOUETTE := preload("res://assets/ui/gear/silhouette.png")
const LEAF := preload("res://assets/ui/gear/leaf_silhouette.png")
const SILHOUETTE_COLOR := Color(UiStyle.COLOR_INK_DISABLED, 0.6)
const LEAF_OFFSET := Vector2i(94, 14)  ## lewy górny róg liścia względem sylwetki (obok ramienia)
const LEAF_BLADE := Vector2i(14, 27)  ## środek najszerszej części liścia w jego pikselach
## Ramki w pikselach sylwetki (77x196), zmierzone na grafice: środkowy piksel i rozmiar. Rozmiary
## nieparzyste, żeby ramka miała tyle samo pikseli po obu stronach środka.
const BOXES: Dictionary[int, Rect2i] = {
	Item.Slot.HELMET: Rect2i(38, 13, 29, 29),
	Item.Slot.ARMOR: Rect2i(38, 64, 29, 29),
	Item.Slot.WEAPON: Rect2i(5, 102, 37, 37),
	Item.Slot.SHIELD: Rect2i(71, 102, 37, 37),
	Item.Slot.BOOTS: Rect2i(38, 180, 31, 31),  ## jedna ramka na obie stopy (dół ramki = dół sylwetki)
	Item.Slot.BADGE: Rect2i(94 + 14, 14 + 27, 21, 21),  ## na liściu: LEAF_OFFSET + LEAF_BLADE
}
const ICON_ROOM := 24.0  ## ikona powiększana całkowicie, póki mieści się w tylu pikselach
const BOX_FILL := Color(UiStyle.COLOR_WINDOW, 0.85)

var _equipment: Equipment
var _selected := Item.Slot.WEAPON


func show_gear(equipment: Equipment, selected: Item.Slot) -> void:
	_equipment = equipment
	_selected = selected
	queue_redraw()


## Prostokąt ramki miejsca `slot` we współrzędnych tej kontrolki (do ustawienia okienka wyboru).
func box_rect(slot: Item.Slot) -> Rect2:
	var box := BOXES[slot]
	return Rect2(Vector2(_origin() + box.position - box.size / 2), Vector2(box.size))


func _draw() -> void:
	draw_texture(SILHOUETTE, Vector2(_origin()), SILHOUETTE_COLOR)
	draw_texture(LEAF, Vector2(_origin() + LEAF_OFFSET), SILHOUETTE_COLOR)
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
	var icon_size := icon.get_size()
	var room := minf(ICON_ROOM, minf(rect.size.x, rect.size.y) - 4.0)
	var zoom := maxf(1.0, floorf(room / maxf(icon_size.x, icon_size.y)))
	var drawn := icon_size * zoom
	draw_texture_rect(icon, Rect2((rect.get_center() - drawn / 2.0).floor(), drawn), false)


## Lewy górny róg sylwetki: postać z liściem na środku kontrolki, w całych pikselach.
func _origin() -> Vector2i:
	var group := Vector2(LEAF_OFFSET.x + LEAF.get_width(), SILHOUETTE.get_height())
	return Vector2i(((size - group) / 2.0).floor())
