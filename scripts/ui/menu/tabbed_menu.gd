class_name TabbedMenu
extends CanvasLayer
## Menu gry na mapie (Esc): zakładki Bohater, Ekwipunek, Kwiat, Plecak, Mapa, System. Q i E zmieniają zakładkę,
## M prowadzi na mapę (na mapie zamyka), Esc zamyka. Która zakładka jest otwarta, wie MenuTabs;
## treść zakładek to MenuPage. Świat zatrzymuje ten, kto menu otwiera.

signal closed

const LAYER := 50
const PANEL := Rect2(8, 8, 464, 254)
const PAGE := Rect2(0, 22, 464, 214)  ## wewnątrz okna, pod paskiem zakładek
const HINT_Y := 230.0  ## nad listkami dolnej ramki
const FRAME_EDGE := 8.0  ## ramka z pąkami sięga dokładnie do brzegu ekranu
const OPEN_TIME := 0.16  ## okno wsuwa się od dołu
const PAGE_TIME := 0.1  ## nowa zakładka
const SLIDE := 8.0
const MARGIN := 14.0
const DIM := Color(UiStyle.COLOR_OUTLINE, 0.6)

## Zapis gry w miejscu bohatera: funkcja () -> bool; ustawia mapa przed open().
var save_game := Callable()

var _tabs: MenuTabs
var _party: Array[Battler]
var _inventory: Inventory
var _wallet: Wallet
var _map: Node
var _ground: TileMapLayer
var _hero_cell: Vector2i

var _window: Panel
var _bar: MenuTabBar
var _page: MenuPage
var _hint: Label


func _init(party: Array[Battler], inventory: Inventory, wallet: Wallet, map: Node, ground: TileMapLayer, hero_cell: Vector2i) -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_party = party
	_inventory = inventory
	_wallet = wallet
	_map = map
	_ground = ground
	_hero_cell = hero_cell


## Pokazuje menu na zakładce `start`; `closed` po zamknięciu.
func open(start := MenuTabs.Tab.HERO) -> void:
	_tabs = MenuTabs.new(start)
	var dim := ColorRect.new()
	dim.color = DIM
	dim.size = get_viewport().get_visible_rect().size
	add_child(dim)
	_window = UiStyle.make_panel(PANEL)
	var frame := UiStyle.window_style(true)
	frame.set_expand_margin_all(FRAME_EDGE)
	_window.add_theme_stylebox_override("panel", frame)
	add_child(_window)
	_slide_in(_window, OPEN_TIME)
	_bar = MenuTabBar.new(PANEL.size.x)
	_window.add_child(_bar)
	_hint = UiStyle.make_label("", UiStyle.COLOR_INK_NARRATION)
	_hint.position = Vector2(MARGIN, HINT_Y)
	_hint.size.x = PANEL.size.x - MARGIN * 2
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_window.add_child(_hint)
	_show_page()
	Controls.device_changed.connect(_refresh_hint)


func _unhandled_input(event: InputEvent) -> void:
	var used := _page.handle(event)
	if not used and not _page.is_busy():
		used = _handle_menu_key(event)
	if used:
		Sound.menu(event)
		get_viewport().set_input_as_handled()
		_hint.text = _page.hint()


## Klawisze samego menu: zakładki, skrót do mapy, zamknięcie.
func _handle_menu_key(event: InputEvent) -> bool:
	if event.is_action_pressed("tab_prev"):
		_switch(-1)
	elif event.is_action_pressed("tab_next"):
		_switch(1)
	elif event.is_action_pressed("map"):
		if _tabs.press_map():
			_show_page()
		else:
			_close()
	elif event.is_action_pressed("ui_cancel"):
		_close()
	else:
		return false
	return true


func _refresh_hint() -> void:
	_hint.text = _page.hint()


func _switch(step: int) -> void:
	_tabs.step(step)
	_show_page()


func _close() -> void:
	closed.emit()
	queue_free()


## Buduje od nowa treść bieżącej zakładki.
func _show_page() -> void:
	if _page:
		_window.remove_child(_page)
		_page.queue_free()
	_page = _make_page()
	_page.position = PAGE.position
	_page.size = PAGE.size
	_window.add_child(_page)
	_slide_in(_page, PAGE_TIME)
	_bar.show_current(_tabs.current)
	_hint.text = _page.hint()


## Wsuwa `item` o kilka pikseli od dołu i odsłania go.
func _slide_in(item: Control, time: float) -> void:
	var target := item.position.y
	var tween := item.create_tween().set_parallel()  # znika razem z zakładką przy szybkim przełączaniu
	tween.tween_method(func(y: float) -> void: item.position.y = roundf(y), target + SLIDE, target, time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(item, "modulate:a", 1.0, time).from(0.0)


func _make_page() -> MenuPage:
	match _tabs.current:
		MenuTabs.Tab.EQUIPMENT:
			return GearPage.new(_party, _inventory)
		MenuTabs.Tab.FLOWER:
			return FlowerPage.new(_party)
		MenuTabs.Tab.BAG:
			return BagPage.new(_inventory, _wallet)
		MenuTabs.Tab.MAP:
			return MapPage.new(_map, _ground, _hero_cell)
		MenuTabs.Tab.SYSTEM:
			var system := SystemPage.new(save_game)
			system.language_changed.connect(_show_page, CONNECT_DEFERRED)
			return system
	return HeroPage.new(_party, Game.bestiary, Game.has_flag)
