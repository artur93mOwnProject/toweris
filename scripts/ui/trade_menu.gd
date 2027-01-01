class_name TradeMenu
extends CanvasLayer
## Okno sklepu i nauczyciela na mapie: tytuł i sakiewka, lista pozycji z ikonami i cenami, obok duża karta wskazanej
## (DetailCard), a pod listą komunikat (kupione albo czemu nie). Nowa umiejętność ma własną scenę (SkillReveal).
## Sklep z różnymi towarami ma zakładki półek jak główne menu (Shelves; Q i E).
## Strzałki wybierają, Enter kupuje, Esc zamyka. Tylko wyświetlanie; zasady kupna są w Offer. Świat zatrzymuje ten, kto okno otwiera.

signal closed

const LAYER := 50
const PANEL := Rect2(24, 24, 432, 222)
const TABS_ROOM := 18.0  ## tyle niżej zaczyna się treść, gdy u góry wiszą zakładki półek
const PADDING := Vector2(12, 8)
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const LIST := Rect2(10, 34, 228, 140)
const MAX_ROWS := 6
const CARD := Rect2(246, 34, 176, 140)
const MESSAGE_Y := 178.0  ## pod listą i kartą, na całą szerokość
const HINT_Y := 198.0
const GOLD_FLASH := 0.35  ## sakiewka mignie po zakupie (sekundy)
const DIM := Color(UiStyle.COLOR_OUTLINE, 0.4)

var _all: Array[Offer] = []
var _offers: Array[Offer] = []  # z otwartej półki
var _tabs: Array[Offer.Shelf] = []  # puste = jedna lista
var _tab := 0
var _bar: MenuTabBar
var _wallet: Wallet
var _cursor := MenuCursor.new()

var _list: IconList
var _gold: Label
var _card: DetailCard
var _message: Label


## Pokazuje okno z pozycjami `offers` sprzedawcy `trader`; `closed` po zamknięciu.
func open(trader: Trader, offers: Array[Offer], wallet: Wallet) -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_all = offers
	_offers = offers
	_tabs = Shelves.tabs(offers)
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
	elif not _tabs.is_empty() and (event.is_action_pressed("tab_prev") or event.is_action_pressed("tab_next")):
		_switch(1 if event.is_action_pressed("tab_next") else -1)
		Sound.menu(event)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_buy()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Sound.menu(event)
		closed.emit()
		queue_free()


## Sąsiednia półka; kursor wraca na górę listy.
func _switch(step: int) -> void:
	_tab = posmod(_tab + step, _tabs.size())
	_offers = Shelves.on(_all, _tabs[_tab])
	_cursor.count = _offers.size()
	_cursor.index = 0
	_message.text = ""
	_bar.show_current(_tab)
	_refresh()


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
	_gold.text = tr("BAG_GOLD") % _wallet.gold
	var entries: Array[IconList.Entry] = []
	for offer in _offers:
		entries.append(IconList.Entry.new(offer.icon(), offer.title(), offer.tag(), offer.refusal(_wallet).is_empty()))
	_list.show_entries(entries, _cursor.index)
	if not _offers.is_empty():
		var chosen := _offers[_cursor.index]
		_card.show_entry(chosen.icon(), chosen.title(), chosen.subtitle(), chosen.tint(), chosen.info())


func _build(trader: Trader) -> void:
	var dim := ColorRect.new()
	dim.color = DIM
	dim.size = get_viewport().get_visible_rect().size
	add_child(dim)
	var frame := UiStyle.make_panel(PANEL if _tabs.is_empty() else PANEL.grow_individual(0, TABS_ROOM / 2.0, 0, TABS_ROOM / 2.0), true)
	add_child(frame)
	var window := Control.new()  # treść; pod wstążkami, jeśli są
	window.position.y = 0.0 if _tabs.is_empty() else TABS_ROOM
	frame.add_child(window)
	if not _tabs.is_empty():
		_add_tabs(frame)
	var width := PANEL.size.x - PADDING.x * 2
	_label(window, tr(trader.title), PADDING.y, width, UiStyle.COLOR_INK_HIGHLIGHT)
	_gold = _label(window, "", PADDING.y, width, UiStyle.COLOR_INK)
	_gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	window.add_child(StripedPanel.new(LIST, MAX_ROWS, IconList.ROW_HEIGHT))
	_list = IconList.new(LIST.position + Vector2.ONE, LIST.size.x - 2.0, MAX_ROWS)
	window.add_child(_list)
	_card = DetailCard.new(CARD)
	window.add_child(_card)
	_message = _label(window, "", MESSAGE_Y, width, UiStyle.COLOR_INK)
	var hint := _label(window, ControlNames.fill(tr("TRADE_HINT" if _tabs.is_empty() else "TRADE_HINT_TABS")), HINT_Y, width, UiStyle.COLOR_INK_NARRATION)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _add_tabs(frame: Control) -> void:
	var titles: Array[String] = []
	var colors: Array[Color] = []
	for shelf in _tabs:
		titles.append(Shelves.TITLES[shelf])
		colors.append(Shelves.COLORS[shelf])
	_bar = MenuTabBar.new(PANEL.size.x, titles, colors)
	frame.add_child(_bar)
	_bar.show_current(_tab)


func _label(parent: Control, text: String, y: float, width: float, color: Color) -> Label:
	var label := UiStyle.make_label(text, color)
	label.position = Vector2(PADDING.x, y)
	label.size = Vector2(width, LINE_HEIGHT)
	parent.add_child(label)
	return label
