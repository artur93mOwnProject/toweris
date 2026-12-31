class_name CardFront
extends Control
## Lewa strona Karty Cruxera: wstążka z tytułem i Liściem, portret, imię, poziom, etap bloomu, najwyższe piętro,
## dopisek egzaminatora i puste miejsca na pieczęcie władców pięter. Tylko rysuje; dane daje Battler i CruxerRecord.

const PORTRAITS := preload("res://data/portraits.tres")
const LEAF := preload("res://assets/items/leaf_pin.png")
const RIBBON := Color("2c6e49")
const RIBBON_HEIGHT := 24.0
const LEAF_BOX := Rect2(188, 3, 32, 36)
const LEAF_SCALE := 2
const PORTRAIT := Rect2(10, 34, 64, 64)
const TEXT_X := 84.0
const TEXT_Y := 30.0
const MARGIN := 10.0
const REMARK_Y := 102.0
const SEALS_Y := 144.0  ## podpis pieczęci
const SEAL_RADIUS := 10.0
const SEAL_STEP := 26.0
const SEAL_CENTER_Y := 180.0
const SEAL_DASHES := 12

var _member: Battler
var _remark: String


func _init(rect: Rect2, member: Battler, remark: String) -> void:
	position = rect.position
	size = rect.size
	_member = member
	_remark = remark


func _ready() -> void:
	_label(Vector2(MARGIN, 2), tr("CARD_TITLE"), UiStyle.COLOR_TEXT)
	add_child(UiStyle.make_border(PORTRAIT))
	var portrait := TextureRect.new()
	portrait.texture = PORTRAITS.portraits.get(_member.stats.display_name)
	portrait.position = PORTRAIT.position
	add_child(portrait)
	var lines: Array[String] = [_member.display_name(), tr("HERO_LEVEL") % _member.level,
			tr("CARD_BLOOM") % tr(FlowerPage.STAGE_NAMES[_member.bloom_stage]), tr("CARD_FLOOR") % CruxerRecord.highest_floor()]
	for i in lines.size():
		_label(Vector2(TEXT_X, TEXT_Y + i * UiStyle.LINE_HEIGHT), lines[i], UiStyle.COLOR_INK_HIGHLIGHT if i == 0 else UiStyle.COLOR_INK)
	if not _remark.is_empty():
		var note := _label(Vector2(MARGIN, REMARK_Y), "", UiStyle.COLOR_INK_NARRATION)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.size.x = size.x - MARGIN * 2
		note.text = tr(_remark)  # na końcu, bo długi tekst rozepchnąłby jeszcze niezłamaną etykietę
	_label(Vector2(MARGIN, SEALS_Y), tr("CARD_SEALS"), UiStyle.COLOR_INK)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.COLOR_ROW.lerp(UiStyle.COLOR_WINDOW, 0.6))
	for x in range(6, int(size.x), 12):  # znak wodny z drobnych listków
		for y in range(int(RIBBON_HEIGHT) + 6, int(size.y), 12):
			draw_rect(Rect2(x + (y / 12 % 2) * 6, y, 2, 1), Color(UiStyle.COLOR_ROW, 0.7))
	draw_rect(Rect2(0, 0, size.x, RIBBON_HEIGHT), RIBBON)
	draw_rect(Rect2(0, 0, size.x, 2), RIBBON.lightened(0.25))
	draw_rect(Rect2(0, RIBBON_HEIGHT - 2, size.x, 2), RIBBON.darkened(0.35))
	draw_rect(LEAF_BOX.grow(1), UiStyle.COLOR_BORDER)
	draw_rect(LEAF_BOX, UiStyle.COLOR_WINDOW)
	var leaf := LEAF.get_size() * LEAF_SCALE
	draw_texture_rect(LEAF, Rect2((LEAF_BOX.get_center() - leaf / 2.0).round(), leaf), false)
	for i in CruxerRecord.SEALS:
		_draw_empty_seal(Vector2(MARGIN + SEAL_RADIUS + 2 + i * SEAL_STEP, SEAL_CENTER_Y))
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.COLOR_BORDER, false, 1.0)


## Kółko z kresek: tu kiedyś będzie pieczęć.
func _draw_empty_seal(center: Vector2) -> void:
	draw_circle(center, SEAL_RADIUS, UiStyle.COLOR_ROW.lerp(UiStyle.COLOR_WINDOW, 0.2))
	for i in SEAL_DASHES:
		var from := TAU * i / SEAL_DASHES
		draw_arc(center, SEAL_RADIUS, from, from + TAU / SEAL_DASHES * 0.6, 4, UiStyle.COLOR_INK_DISABLED, 1.0)


func _label(at: Vector2, text: String, color: Color) -> Label:
	var label := UiStyle.make_label(text, color)
	label.position = at
	add_child(label)
	return label
