class_name DuoCutIn
extends CanvasLayer
## Zbliżenie przed wspólną techniką (DuoStrike): przez ekran przecina się skośny pas, z lewej wjeżdża portret bohatera na tle
## ognia, z prawej portret partnera na tle cierni, pod spodem nazwa techniki. Trwa ok. sekundy, sam znika.
## Wszystko przesuwa się o całe piksele. Użycie: await DuoCutIn.present(self, bohater, partner, "Płonący Cierń")

const PORTRAITS := preload("res://data/portraits.tres")
const LAYER := 60
const SCREEN := Vector2(480, 270)
const MIDDLE := 112.0  ## środek pasa na ekranie
const HALF := 34.0  ## połowa wysokości otwartego pasa
const LEAN := 18.0  ## o tyle pikseli skośna granica połówek jest dalej u góry niż u dołu
const OPEN_TIME := 0.12
const SLIDE_TIME := 0.2
const HOLD_TIME := 0.55
const CLOSE_TIME := 0.1
const PORTRAIT_SIDE := 64.0
const PORTRAIT_GAP := 26.0  ## portrety stoją tyle pikseli od środka
const STREAKS := 14
const STREAK_SPEED := 620.0
const FIRE: Array[Color] = [Color("8c2410"), Color("d8561c"), Color("ffb347")]
const THORN: Array[Color] = [Color("3a1656"), Color("6c3490"), Color("c48ae0")]
const EDGE := Color("fff0c0")
const FEELING := {"NAME_HERO": "NAME_HERO/resolve"}  ## mina pasująca do ciosu

var _left: Texture2D
var _right: Texture2D
var _canvas := Control.new()
var _name: Label
var _time := 0.0


static func present(parent: Node, user: Battler, partner: Battler, title: String) -> void:
	var cut := DuoCutIn.new()
	cut.name = "DuoCutIn"
	cut._left = portrait_of(user)
	cut._right = portrait_of(partner)
	cut._name = UiStyle.make_label(title, UiStyle.COLOR_HIGHLIGHT)
	parent.add_child(cut)
	await parent.get_tree().create_timer(length()).timeout
	cut.queue_free()


static func portrait_of(battler: Battler) -> Texture2D:
	var key := battler.stats.display_name
	return PORTRAITS.portraits.get(FEELING.get(key, key), PORTRAITS.portraits.get(key))


static func length() -> float:
	return OPEN_TIME + SLIDE_TIME + HOLD_TIME + CLOSE_TIME


## Połowa wysokości pasa w chwili `time`: rozcina się, trzyma i zamyka (całe piksele).
static func half_height(time: float) -> int:
	var closing := (length() - time) / CLOSE_TIME
	return roundi(HALF * clampf(minf(time / OPEN_TIME, closing), 0.0, 1.0))


## Jak daleko od swojego miejsca jest portret w chwili `time` (0 = na miejscu).
static func slide(time: float) -> int:
	var part := clampf((time - OPEN_TIME) / SLIDE_TIME, 0.0, 1.0)
	return roundi(SCREEN.x / 2.0 * pow(1.0 - part, 3.0))


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas.size = Vector2(SCREEN.x, HALF * 2.0)
	_canvas.clip_contents = true
	_canvas.draw.connect(_paint)
	add_child(_canvas)
	UiStyle.add_outline(_name)
	_name.add_theme_font_size_override("font_size", UiStyle.TITLE_FONT_SIZE)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.position = Vector2(0, MIDDLE + HALF - 14.0)
	_name.size.x = SCREEN.x
	add_child(_name)
	_layout()


func _process(delta: float) -> void:
	_time += delta
	_layout()


func _layout() -> void:
	var half := half_height(_time)
	_canvas.position = Vector2(0, MIDDLE - half)
	_canvas.size = Vector2(SCREEN.x, half * 2)
	_name.visible = _time > OPEN_TIME + SLIDE_TIME * 0.5 and _time < length() - CLOSE_TIME
	_canvas.queue_redraw()


func _paint() -> void:
	var size := _canvas.size
	if size.y < 2.0:
		return
	var middle := size.x / 2.0
	for y in int(size.y):  # skośna granica rysowana wierszami, żeby schodki były równe
		var edge := roundf(middle + LEAN * (1.0 - 2.0 * y / size.y))
		_canvas.draw_rect(Rect2(0, y, edge, 1), FIRE[0])
		_canvas.draw_rect(Rect2(edge, y, size.x - edge, 1), THORN[0])
	_streaks(FIRE, 0.0, middle - LEAN, -1.0)
	_streaks(THORN, middle + LEAN, size.x, 1.0)
	var shift := slide(_time)
	var top := size.y / 2.0 - PORTRAIT_SIDE / 2.0 + 2.0
	_portrait(_left, Vector2(middle - PORTRAIT_GAP - PORTRAIT_SIDE - shift, top), false)
	_portrait(_right, Vector2(middle + PORTRAIT_GAP + shift, top), true)
	for y in int(size.y):
		_canvas.draw_rect(Rect2(roundf(middle + LEAN * (1.0 - 2.0 * y / size.y)) - 1.0, y, 3, 1), EDGE)
	_canvas.draw_rect(Rect2(0, 0, size.x, 2), EDGE)
	_canvas.draw_rect(Rect2(0, size.y - 2, size.x, 2), EDGE)


## Smugi pędu na połówce pasa od `from` do `to`, w stronę `way`.
func _streaks(colors: Array[Color], from: float, to: float, way: float) -> void:
	var width := to - from
	for i in STREAKS:
		var long := 24.0 + 13.0 * (i * 7 % 5)
		var at := fposmod(i * 61.0 + way * _time * STREAK_SPEED, width + long) - long
		var y := roundf(fposmod(i * 23.0 + 5.0, _canvas.size.y))
		var start := roundf(maxf(from + at, from))
		var end := roundf(minf(from + at + long, to))
		if end > start:
			_canvas.draw_rect(Rect2(start, y, end - start, 1 + i % 2), colors[1 + int(i % 4 == 0)])


func _portrait(texture: Texture2D, at: Vector2, mirrored: bool) -> void:
	if texture == null:
		return
	var rect := Rect2(at.round(), texture.get_size())
	if mirrored:
		rect.size.x = -rect.size.x
	_canvas.draw_texture_rect(texture, rect, false)
