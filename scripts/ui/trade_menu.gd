class_name TradeMenu
extends CanvasLayer
## Okno sklepu i nauczyciela na mapie: tytuł i sakiewka, lista pozycji z ikonami i cenami, obok duża karta wskazanej
## (DetailCard), a pod listą komunikat (kupione albo czemu nie). Nowa umiejętność ma własną scenę (SkillReveal).
## Strzałki wybierają, Enter kupuje, Esc zamyka. Tylko wyświetlanie; zasady kupna są w Offer. Świat zatrzymuje ten, kto okno otwiera.

signal closed

const LAYER := 50
const PANEL := Rect2(24, 24, 432, 222)
const PADDING := Vector2(12, 8)
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const LIST_TOP := 34.0
const LIST_WIDTH := 222.0
const MAX_ROWS := 6
const ROW_HEIGHT := 22.0
const CARD := Rect2(246, 34, 176, 140)
const MESSAGE_Y := 178.0  ## pod listą i kartą, na całą szerokość
const HINT_Y := 198.0
const ICON_BOX := Vector2(16, 16)
const TEXT_X := 22.0
const GOLD_FLASH := 0.35  ## sakiewka mignie po zakupie (sekundy)
const DIM := Color(UiStyle.COLOR_OUTLINE, 0.4)

var _offers: Array[Offer] = []
var _wallet: Wallet
var _cursor := MenuCursor.new()
var _scroll := ListScroll.new(MAX_ROWS)

var _icons: Array[TextureRect] = []
var _rows: Array[Label] = []
var _tags: Array[Label] = []
var _gold: Label
var _highlight: Panel
var _card: DetailCard
var _message: Label
var _arrow_up: Polygon2D
var _arrow_down: Polygon2D


## Pokazuje okno z pozycjami `offers` sprzedawcy `trader`; `closed` po zamknięciu.
func open(trader: Trader, offers: Array[Offer], wallet: Wallet) -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_offers = offers
	_wallet = wallet
	_cursor.count = offers.size()
	_build(trader)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	var step := MenuCursor.step_from(event)
	if step != 0:
		_cursor.move(step)
		Sound.menu(event)
		_message.text = ""
		_refresh()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_buy()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Sound.menu(event)
		closed.emit()
		queue_free()


func _buy() -> void:
	if _offers.is_empty():
		return
	var offer := _offers[_cursor.index]
	var refusal := offer.refusal(_wallet)
	var bought := offer.buy(_wallet)
	Sound.play(offer.sound() if bought else &"cancel")
	if bought:
		_celebrate(offer)
	_message.text = offer.done_text() if bought else tr(refusal)
	_message.add_theme_color_override("font_color", UiStyle.COLOR_INK_BETTER if bought else UiStyle.COLOR_INK_WORSE)
	_refresh()


## Udany zakup: płatki nad kartą i mignięcie sakiewki, a przy nauce pełna scena nowej umiejętności.
func _celebrate(offer: Offer) -> void:
	create_tween().tween_property(_gold, "modulate", Color.WHITE, GOLD_FLASH).from(Color(2.2, 1.7, 0.6))
	if offer.teaches():
		SkillReveal.present(self, offer.teaches())
	else:
		add_child(PetalBurst.new(_card.icon_center(), offer.tint().lightened(0.3)))


func _refresh() -> void:
	_scroll.follow(_cursor.index, _offers.size())
	_gold.text = tr("BAG_GOLD") % _wallet.gold
	for i in MAX_ROWS:
		var shown := i < _scroll.shown(_offers.size())
		_icons[i].visible = shown
		_rows[i].visible = shown
		_tags[i].visible = shown
		if not shown:
			continue
		var index := _scroll.top + i
		var offer := _offers[index]
		var active := index == _cursor.index
		var usable := offer.refusal(_wallet).is_empty()
		_icons[i].texture = offer.icon()
		if active:
			_highlight.position.y = i * ROW_HEIGHT
		_rows[i].text = offer.title()
		UiStyle.paint_choice(_rows[i], active, usable or active)
		_tags[i].text = offer.tag()
		UiStyle.paint_choice(_tags[i], false, usable)
	if not _offers.is_empty():
		var chosen := _offers[_cursor.index]
		_card.show_entry(chosen.icon(), chosen.title(), chosen.subtitle(), chosen.tint(), chosen.info())
	_arrow_up.visible = _scroll.more_above()
	_arrow_down.visible = _scroll.more_below(_offers.size())


func _build(trader: Trader) -> void:
	var dim := ColorRect.new()
	dim.color = DIM
	dim.size = get_viewport().get_visible_rect().size
	add_child(dim)
	var window := UiStyle.make_panel(PANEL, true)
	add_child(window)
	var width := PANEL.size.x - PADDING.x * 2
	_label(window, tr(trader.title), PADDING.y, width, UiStyle.COLOR_INK_HIGHLIGHT)
	_gold = _label(window, "", PADDING.y, width, UiStyle.COLOR_INK)
	_gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var list := Control.new()
	list.position = Vector2(0, LIST_TOP)
	list.size = Vector2(LIST_WIDTH, MAX_ROWS * ROW_HEIGHT)
	window.add_child(list)
	_highlight = UiStyle.make_row_highlight(LIST_WIDTH)
	_highlight.position.x = PADDING.x - 6.0
	_highlight.size.y = ROW_HEIGHT - 2.0
	list.add_child(_highlight)
	for i in MAX_ROWS:
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.position = Vector2(PADDING.x, i * ROW_HEIGHT + 2.0)
		icon.size = ICON_BOX
		list.add_child(icon)
		_icons.append(icon)
		var row := _label(list, "", i * ROW_HEIGHT + 1.0, LIST_WIDTH - TEXT_X, UiStyle.COLOR_INK)
		row.position.x += TEXT_X
		_rows.append(row)
		var tag := _label(list, "", i * ROW_HEIGHT + 1.0, LIST_WIDTH - 14.0, UiStyle.COLOR_INK)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_tags.append(tag)
	_arrow_up = UiStyle.make_scroll_arrow(list, true)
	_arrow_down = UiStyle.make_scroll_arrow(list, false)

	_card = DetailCard.new(CARD)
	window.add_child(_card)
	_message = _label(window, "", MESSAGE_Y, width, UiStyle.COLOR_INK)
	var hint := _label(window, ControlNames.fill(tr("TRADE_HINT")), HINT_Y, width, UiStyle.COLOR_INK_NARRATION)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _label(parent: Control, text: String, y: float, width: float, color: Color) -> Label:
	var label := UiStyle.make_label(text, color)
	label.position = Vector2(PADDING.x, y)
	label.size = Vector2(width, LINE_HEIGHT)
	parent.add_child(label)
	return label
