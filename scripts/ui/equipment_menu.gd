class_name EquipmentMenu
extends CanvasLayer
## Okno ekwipunku nad walką (płatek Ekwipunek): ramka i tytuł wokół EquipmentPage. Poza walką to samo
## jest zakładką Bohater w TabbedMenu. Enter = wybierz, Esc = wróć / zamknij.

signal closed

const LAYER := 50
const PANEL := Rect2(40, 20, 400, 230)
const PAGE := Rect2(0, 22, 400, 204)  ## wewnątrz okna, nad dolną łodyżką ramki
const PADDING := Vector2(12, 8)
const HINT_WIDTH := 150.0

var _page: EquipmentPage


## Pokazuje okno dla postaci `battler` i plecaka `inventory`; `closed` po zamknięciu.
func open(battler: Battler, inventory: Inventory) -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	var window := UiStyle.make_panel(PANEL, true)
	add_child(window)
	var title := UiStyle.make_label(tr("EQUIP_TITLE"), UiStyle.COLOR_INK_HIGHLIGHT)
	title.position = PADDING
	window.add_child(title)
	var hint := UiStyle.make_label(ControlNames.fill(tr("EQUIP_HINT")), UiStyle.COLOR_INK_DISABLED)
	hint.position = Vector2(PANEL.size.x - HINT_WIDTH, PADDING.y)
	window.add_child(hint)
	_page = EquipmentPage.new(battler, inventory)
	_page.position = PAGE.position
	_page.size = PAGE.size
	window.add_child(_page)


func _unhandled_input(event: InputEvent) -> void:
	if _page.handle(event):
		Sound.menu(event)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Sound.menu(event)
		closed.emit()
		queue_free()
