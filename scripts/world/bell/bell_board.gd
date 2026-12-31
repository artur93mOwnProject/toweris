class_name BellBoard
extends CanvasLayer
## Licznik nad dzwonem: imię, rosnące punkty, pasek z zaznaczonym progiem i wynik. Tylko wyświetla; liczby daje BellScore.

const LAYER := 15  ## nad mapą, pod dialogiem
const RECT := Rect2(160, 6, 160, 64)
const BAR := Rect2(12, 49, 136, 5)
const NUMBER_Y := 13.0
const WILD_TIME := 1.5  ## tyle sekund licznik szaleje, zanim pokaże wynik bohatera
const TICK := 7  ## co tyle punktów słychać licznik
const COLOR_FILL := Color("e0a63a")
const COLOR_PASS := Color("4f9d52")
const COLOR_FAIL := Color("b8361e")
const STAMP_SIZE := Vector2(84, 18)
const STAMP_AT := Vector2(38, 56)

var speed := 1.0

var _score := 0
var _time := 0.0
var _wild := false
var _ticks := 0
var _panel: Panel
var _name: Label
var _number: Label
var _bar := Control.new()
var _stamp: Panel
var _verdict: Label


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_panel = UiStyle.make_panel(RECT)
	add_child(_panel)
	_name = _label(_panel, 0.0, UiStyle.FONT_SIZE)
	_number = _label(_panel, NUMBER_Y, UiStyle.TITLE_FONT_SIZE)
	_bar.draw.connect(_paint_bar)
	_panel.add_child(_bar)
	_stamp = Panel.new()
	_stamp.position = STAMP_AT
	_stamp.size = STAMP_SIZE
	_panel.add_child(_stamp)
	_verdict = _label(_stamp, 0.0, UiStyle.FONT_SIZE)
	_verdict.add_theme_color_override("font_color", UiStyle.COLOR_TEXT)
	hide()
	set_process(false)


## Pusty licznik dla kogoś, kto podchodzi do dzwonu.
func announce(who: String) -> void:
	_name.text = who
	_reset(0)
	show()


## Liczy od zera do `score`; wraca, gdy licznik się zatrzyma i widać wynik.
func count(score: int) -> void:
	_reset(score)
	set_process(true)
	while _time < BellScore.COUNT_TIME:
		await get_tree().process_frame
	_settle(score)


## Licznik się zatrzymuje: ostateczna liczba i wynik.
func _settle(score: int) -> void:
	set_process(false)
	_wild = false
	_show_points(score)
	var passed := BellScore.passed(score)
	_stamp_with("BELL_BOARD_PASS" if passed else ("BELL_BOARD_FAIL" if score > 0 else "BELL_BOARD_SILENT"), COLOR_PASS if passed else COLOR_FAIL)


## Licznik szaleje, jakby nie umiał policzyć uderzenia, i nagle staje na `score` (dzwon odpowiada bohaterowi).
func go_wild(who: String, score: int) -> void:
	announce(who)
	_wild = true
	set_process(true)
	while _time < WILD_TIME:
		await get_tree().process_frame
	_settle(score)


func _process(delta: float) -> void:
	_time += delta * speed
	if _wild:
		_number.text = "%03d" % randi_range(0, 999)
		_bar.queue_redraw()
		return
	var points := BellScore.shown(_score, _time)
	if points / TICK != _ticks:
		_ticks = points / TICK
		Sound.play(&"cursor")
	_show_points(points)


func _reset(score: int) -> void:
	_score = score
	_time = 0.0
	_ticks = 0
	_wild = false
	_stamp.hide()
	_show_points(0)


func _show_points(points: int) -> void:
	_number.text = str(points)
	_bar.queue_redraw()


func _stamp_with(key: String, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = UiStyle.COLOR_BORDER
	style.set_border_width_all(1)
	_stamp.add_theme_stylebox_override("panel", style)
	_verdict.text = tr(key)
	_stamp.show()


func _paint_bar() -> void:
	var part := randf() if _wild else BellScore.bar_part(int(_number.text))
	UiStyle.draw_bar(_bar, BAR, part, COLOR_PASS if part >= BellScore.bar_part(BellScore.PASS) else COLOR_FILL, UiStyle.COLOR_BAR_EMPTY)
	var mark := BAR.position + Vector2(roundf(BAR.size.x * BellScore.bar_part(BellScore.PASS)), 0)
	_bar.draw_rect(Rect2(mark + Vector2(-1, -4), Vector2(2, BAR.size.y + 8)), UiStyle.COLOR_INK_HIGHLIGHT)  # próg zaliczenia


func _label(parent: Control, y: float, font_size: int) -> Label:
	var label := UiStyle.make_label("")
	label.add_theme_font_size_override("font_size", font_size)
	label.position.y = y
	label.size.x = parent.size.x
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label
