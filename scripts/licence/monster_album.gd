class_name MonsterAlbum
extends Control
## Prawa strona Karty Cruxera: album spotkanych potworów. Kafelki z obrazkami przewijają się rzędami, a pod nimi jest
## opis wybranego: nazwa, odkryte słabości i odporności. Boss ma czerwoną ramkę.

const COLUMNS := 4
const ROWS := 2  ## tyle rzędów widać naraz
const TILE := Vector2(48, 44)
const GAP := 3.0
const GRID := Vector2(6, 25)
const DETAIL_Y := 122.0
const DETAIL_X := 10.0
const TITLE_X := 10.0
const RIBBON := Color("8a4a2a")
const RIBBON_HEIGHT := 22.0

var index := 0

var _monsters: Array[BattlerStats]
var _bodies: Array[Rect2] = []  ## widoczna część obrazka każdego potwora
var _bestiary: Bestiary
var _scroll := ListScroll.new(ROWS)
var _name: Label
var _facts: Array[Label] = []
var _up: Polygon2D
var _down: Polygon2D


func _init(rect: Rect2, bestiary: Bestiary) -> void:
	position = rect.position
	size = rect.size
	_bestiary = bestiary
	_monsters = CruxerRecord.monsters(bestiary)
	for stats in _monsters:
		_bodies.append(Rect2(stats.battle_texture.get_image().get_used_rect()) if stats.battle_texture else Rect2())


func _ready() -> void:
	_label(Vector2(TITLE_X, 1), tr("CARD_BESTIARY"), UiStyle.COLOR_TEXT)
	var count := _label(Vector2(TITLE_X, 1), str(_monsters.size()), UiStyle.COLOR_TEXT)
	count.size.x = size.x - TITLE_X * 2
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_name = _label(Vector2(DETAIL_X, DETAIL_Y), "", UiStyle.COLOR_INK_HIGHLIGHT)
	for i in 2:
		var fact := _label(Vector2(DETAIL_X, DETAIL_Y + (i + 1) * UiStyle.LINE_HEIGHT), "", UiStyle.COLOR_INK)
		fact.size.x = size.x - DETAIL_X * 2
		fact.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_facts.append(fact)
	_refresh()


func _process(_delta: float) -> void:
	queue_redraw()  # pulsowanie ramki wyboru


## Przesuwa wybór o `step` kratek (kolumna, rząd); false, gdy nie ma dokąd.
func move(step: Vector2i) -> bool:
	var next := index + step.x + step.y * COLUMNS
	if step == Vector2i.ZERO or next < 0 or next >= _monsters.size():
		return false
	index = next
	_refresh()
	return true


func _refresh() -> void:
	_scroll.follow(index / COLUMNS, ceili(float(_monsters.size()) / COLUMNS))
	if _monsters.is_empty():
		_facts[0].text = tr("CARD_NO_MONSTERS")
		return
	var stats := _monsters[index]
	_name.text = tr(stats.display_name) + ("  (%s)" % tr("CARD_BOSS") if stats.is_boss else "")
	_facts[0].text = tr("CARD_WEAK") % _names(stats, Element.Affinity.WEAK)
	_facts[1].text = tr("CARD_RESISTS") % _names(stats, Element.Affinity.RESIST)


## Odkryte żywioły po przecinku; "?", gdy nic takiego jeszcze nie odkryto.
func _names(stats: BattlerStats, affinity: Element.Affinity) -> String:
	var names := PackedStringArray()
	for element in CruxerRecord.found(_bestiary, stats, affinity):
		names.append(tr(Element.NAMES[element]))
	return "?" if names.is_empty() else ", ".join(names)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.COLOR_ROW.lerp(UiStyle.COLOR_WINDOW, 0.6))
	draw_rect(Rect2(0, 0, size.x, RIBBON_HEIGHT), RIBBON)
	draw_rect(Rect2(0, 0, size.x, 2), RIBBON.lightened(0.25))
	draw_rect(Rect2(0, RIBBON_HEIGHT - 2, size.x, 2), RIBBON.darkened(0.35))
	draw_rect(Rect2(6, DETAIL_Y - 2, size.x - 12, 1), UiStyle.COLOR_INK_DISABLED)
	for slot in COLUMNS * ROWS:
		var at := _scroll.top * COLUMNS + slot
		var rect := Rect2(GRID + Vector2(slot % COLUMNS, slot / COLUMNS) * (TILE + Vector2.ONE * GAP), TILE)
		if at < _monsters.size():
			_draw_monster(rect, _monsters[at], _bodies[at])
			if at == index:
				UiStyle.draw_selection(self, rect)
		else:
			draw_rect(rect, UiStyle.COLOR_ROW.lerp(UiStyle.COLOR_WINDOW, 0.25))
	var rows := ceili(float(_monsters.size()) / COLUMNS)
	if _scroll.more_above():
		_draw_arrow(GRID.y - 1.0, -1.0)
	if _scroll.more_below(rows):
		_draw_arrow(DETAIL_Y - 4.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.COLOR_BORDER, false, 1.0)


## Obrazek potwora w skali 1:1; większy niż kafelek jest przycięty do środka u góry, gdzie zwykle jest głowa.
func _draw_monster(rect: Rect2, stats: BattlerStats, body: Rect2) -> void:
	draw_rect(rect, UiStyle.COLOR_INK_HIGHLIGHT if stats.is_boss else UiStyle.COLOR_BORDER)
	var inner := rect.grow(-1)
	draw_rect(inner, Color("cfe0b0"))
	draw_rect(Rect2(inner.position.x, inner.end.y - 9, inner.size.x, 9), Color("a9c986"))
	var picture := stats.battle_texture
	if picture == null:
		return
	var part := body.size.min(inner.size - Vector2(2, 3))
	var from := Vector2(body.position.x + floorf((body.size.x - part.x) / 2.0), body.position.y)
	var to := Vector2(inner.position.x + floorf((inner.size.x - part.x) / 2.0), inner.end.y - part.y - (3.0 if part.y < inner.size.y - 3.0 else 0.0))
	draw_texture_rect_region(picture, Rect2(to, part), Rect2(from, part))


func _draw_arrow(y: float, way: float) -> void:
	var x := roundf(size.x / 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 4, y), Vector2(x + 4, y), Vector2(x, y + 4 * way)]), UiStyle.COLOR_INK_HIGHLIGHT)


func _label(at: Vector2, text: String, color: Color) -> Label:
	var label := UiStyle.make_label(text, color)
	label.position = at
	add_child(label)
	return label
