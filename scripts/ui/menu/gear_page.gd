class_name GearPage
extends MenuPage
## Zakładka Ekwipunek: po lewej postać i jej statystyki z podglądem zmiany (przed > po),
## po prawej sylwetka z ramkami na 6 miejsc (GearDoll). Strzałki skaczą po ramkach (GearSlotGrid),
## Enter otwiera okienko z pasującymi rzeczami z plecaka, Z i C zmieniają postać (PartyPicker).
## Zasady zakładania są w Equipment, wiersze podglądu w EquipPreview; tu tylko wyświetlanie i wejście.

const MARGIN := 12.0
const TOP := 4.0
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const LEFT_WIDTH := 248.0  ## lewa połowa: postać i statystyki
const NAME_WIDTH := 100.0  ## imię między strzałkami
const ARROW_GAP := 14.0
const FIGURE_FEET := Vector2(58, 138)  ## stopy postaci (środek dołu sprite'a)
const FIGURE_SCALE := 2.0
const STATS_X := 116.0
const STATS_TOP_LINE := 1
const FIGURE_BOX := Rect2(10, 24, 94, 128)
const STATS_BOX := Rect2(110, 22, 136, 130)
const CARD := Rect2(10, 154, 236, 58)  ## pod statystykami: wybrane miejsce i rzecz
const CHOICE_ROWS := 6
const LIST_WIDTH := 166.0
const LIST_GAP := 4.0
const LIST_PADDING := 4.0
const GROUND := Vector2(30, 7)  ## półosie cienia pod nogami postaci

var _picker: PartyPicker
var _inventory: Inventory
var _grid := GearSlotGrid.new()
var _choosing := false  ## otwarte okienko z rzeczami dla wybranego miejsca
var _cursor := MenuCursor.new()
var _choices: Array[Item] = []

var _name: Label
var _level: Label
var _card: DetailCard
var _stat_names: Array[Label] = []
var _stat_values: Array[Label] = []
var _figure_root: Node2D
var _gear_layers: Node2D  ## warstwy założonych rzeczy; dziecko sprite'a postaci (ta sama skala i pozycja)
var _doll: GearDoll
var _list_panel: Panel
var _list: IconList


func _init(party: Array[Battler], inventory: Inventory) -> void:
	_picker = PartyPicker.new(party)
	_inventory = inventory


func _ready() -> void:
	_build()
	_show_hero()


func handle(event: InputEvent) -> bool:
	if _choosing:
		return _handle_list(event)
	if event.is_action_pressed("party_prev") or event.is_action_pressed("party_next"):
		if not _picker.step(-1 if event.is_action_pressed("party_prev") else 1):
			return false
		_show_hero()
		return true
	var direction := _direction(event)
	if direction != Vector2i.ZERO:
		_grid.move(direction)
	elif event.is_action_pressed("ui_accept"):
		_open_list()
	else:
		return false
	_refresh()
	return true


func is_busy() -> bool:
	return _choosing


func hint() -> String:
	if _choosing:
		return ControlNames.fill(tr("GEAR_HINT_CHOOSE"))
	return ControlNames.fill(tr("GEAR_HINT_PARTY")) if _picker.can_switch() else ControlNames.fill(tr("GEAR_HINT"))


## Cień na ziemi pod postacią (tło rysuje StripedPanel pod spodem).
func _draw_ground(ground: Control) -> void:
	var center := FIGURE_FEET - Vector2(0, 5)
	for y in range(-int(GROUND.y), int(GROUND.y) + 1):
		var half := floorf(GROUND.x * sqrt(1.0 - pow(y / GROUND.y, 2)))
		ground.draw_rect(Rect2(center + Vector2(-half, y), Vector2(half * 2, 1)), Color(UiStyle.COLOR_INK, 0.18))


func _handle_list(event: InputEvent) -> bool:
	if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_cursor.move(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_cursor.move(1)
	elif event.is_action_pressed("ui_accept"):
		_wear_choice()
	elif event.is_action_pressed("ui_cancel"):
		_choosing = false
	else:
		return false
	_refresh()
	return true


func _open_list() -> void:
	_choosing = true
	_choices = _hero().gear_choices(_grid.current, _inventory)
	_cursor.count = _choices.size()
	_cursor.index = 0


func _wear_choice() -> void:
	_choosing = false
	if _choices.is_empty():
		return
	var choice := _choices[_cursor.index]
	if choice:
		_hero().equipment.equip(choice, _inventory)
		Sound.play(&"equip")
	else:
		_hero().equipment.unequip(_grid.current, _inventory)


func _hero() -> Battler:
	return _picker.current()


## Nowa postać: imię, poziom, animowana sylwetka, potem reszta.
func _show_hero() -> void:
	var hero := _hero()
	if hero == null:
		return
	_name.text = hero.display_name()
	_level.text = tr("HERO_LEVEL") % hero.level
	for child in _figure_root.get_children():
		child.queue_free()
	var figure := _make_figure(hero.stats)
	_gear_layers = Node2D.new()
	figure.get_child(0).add_child(_gear_layers)
	_figure_root.add_child(figure)
	_refresh()


func _refresh() -> void:
	var hero := _hero()
	if hero == null:
		return
	var slot := _grid.current
	var worn := hero.equipment.item_in(slot)
	var candidate := worn
	if _choosing and not _choices.is_empty():
		candidate = _choices[_cursor.index]
	var rows := EquipPreview.rows(hero, slot, candidate)
	for i in rows.size():
		_stat_names[i].text = tr(rows[i].key)
		_stat_values[i].text = rows[i].before if rows[i].change == 0 else "%s > %s" % [rows[i].before, rows[i].after]
		_stat_values[i].add_theme_color_override("font_color", _change_color(rows[i].change))
	_card.show_entry(ItemLook.tile(candidate) if candidate else null, tr("GEAR_SLOT_ITEM") % [tr(_slot_key(slot)), _item_name(candidate)], "",
			ItemLook.SLOT_COLORS[slot], tr(candidate.description) if candidate else "")
	_doll.show_gear(hero.equipment, slot)
	if hero.stats.shows_gear:
		_show_gear_layers(hero.equipment)
	_refresh_list()


## Założone rzeczy na postaci (kolejność z GearLayers); po zdjęciu rzeczy jej warstwa znika.
func _show_gear_layers(equipment: Equipment) -> void:
	for child in _gear_layers.get_children():
		child.queue_free()
	for texture in GearLayers.layers(equipment):
		var layer := Sprite2D.new()
		layer.texture = texture
		layer.centered = false
		_gear_layers.add_child(layer)


func _refresh_list() -> void:
	_list_panel.visible = _choosing
	if not _choosing:
		return
	var entries: Array[IconList.Entry] = []
	for choice in _choices:
		entries.append(IconList.Entry.new(ItemLook.tile(choice) if choice else null, _item_name(choice) if choice else tr("EQUIP_REMOVE")))
	if entries.is_empty():
		entries.append(IconList.Entry.new(null, tr("GEAR_EMPTY"), "", false))
	_list.show_entries(entries, _cursor.index)
	var height := mini(entries.size(), CHOICE_ROWS) * IconList.ROW_HEIGHT + LIST_PADDING * 2
	var box := _doll.box_rect(_grid.current)
	var x := box.end.x + LIST_GAP
	if x + LIST_WIDTH > _doll.size.x:
		x = box.position.x - LIST_GAP - LIST_WIDTH
	var y := clampf(box.position.y, 0.0, _doll.size.y - height)
	_list_panel.position = _doll.position + Vector2(x, y)
	_list_panel.size = Vector2(LIST_WIDTH, height)


func _change_color(change: int) -> Color:
	if change > 0:
		return UiStyle.COLOR_INK_BETTER
	if change < 0:
		return UiStyle.COLOR_INK_WORSE
	return UiStyle.COLOR_INK


func _item_name(item: Item) -> String:
	return tr(item.display_name) if item else tr("EQUIP_NONE")


static func _slot_key(slot: Item.Slot) -> String:
	return "SLOT_" + Item.Slot.keys()[slot]


static func _direction(event: InputEvent) -> Vector2i:
	if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		return Vector2i.UP
	if event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		return Vector2i.DOWN
	if event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		return Vector2i.LEFT
	if event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		return Vector2i.RIGHT
	return Vector2i.ZERO


## Postać przodem, stopy w FIGURE_FEET; stoi (MENU_ANIMATION w menu_frames).
static func _make_figure(stats: BattlerStats) -> Node2D:
	var figure := Node2D.new()
	var sprite: Node2D
	if stats.menu_frames:
		var animated := AnimatedSprite2D.new()
		animated.sprite_frames = stats.menu_frames
		animated.play(BattlerStats.MENU_ANIMATION)
		sprite = animated
	else:
		var still := Sprite2D.new()
		still.texture = stats.battle_texture
		sprite = still
	sprite.set("centered", false)
	sprite.scale = Vector2(FIGURE_SCALE, FIGURE_SCALE)
	figure.add_child(sprite)
	figure.ready.connect(func() -> void:
		var frame_size := _figure_size(sprite)
		sprite.position = Vector2(-frame_size.x / 2.0, -frame_size.y).floor() * FIGURE_SCALE)
	return figure


static func _figure_size(sprite: Node2D) -> Vector2:
	if sprite is AnimatedSprite2D:
		var animated := sprite as AnimatedSprite2D
		return animated.sprite_frames.get_frame_texture(animated.animation, 0).get_size()
	var texture := (sprite as Sprite2D).texture
	return texture.get_size() if texture else Vector2.ZERO


func _build() -> void:
	var arrow_color := UiStyle.COLOR_INK_HIGHLIGHT if _picker.can_switch() else UiStyle.COLOR_INK_DISABLED
	_add_label(Vector2(MARGIN, TOP), arrow_color).text = "<"
	_name = _add_label(Vector2(MARGIN + ARROW_GAP, TOP))
	_name.size.x = NAME_WIDTH
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_label(Vector2(MARGIN + ARROW_GAP + NAME_WIDTH + 4, TOP), arrow_color).text = ">"
	_level = _add_label(Vector2(MARGIN, TOP))
	_level.size.x = LEFT_WIDTH - MARGIN * 2
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	add_child(StripedPanel.new(FIGURE_BOX, 0))
	var ground := Control.new()
	ground.draw.connect(_draw_ground.bind(ground))
	add_child(ground)
	_figure_root = Node2D.new()
	_figure_root.position = FIGURE_FEET
	add_child(_figure_root)

	var row_count := EquipPreview.rows(_hero(), _grid.current, null).size() if _hero() else 0
	add_child(StripedPanel.new(STATS_BOX, row_count, LINE_HEIGHT, TOP + LINE_HEIGHT * STATS_TOP_LINE - STATS_BOX.position.y + 1.0))
	for i in row_count:
		var y := TOP + LINE_HEIGHT * (STATS_TOP_LINE + i)
		_stat_names.append(_add_label(Vector2(STATS_X, y)))
		var value := _add_label(Vector2(STATS_X, y))
		value.size.x = STATS_BOX.end.x - 6.0 - STATS_X
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_stat_values.append(value)

	_card = DetailCard.new(CARD, DetailCard.Layout.SIDE)
	add_child(_card)

	_doll = GearDoll.new()
	_doll.position = Vector2(LEFT_WIDTH, TOP)
	_doll.size = Vector2(size.x - LEFT_WIDTH, size.y - TOP * 2)
	add_child(_doll)

	_list_panel = UiStyle.make_panel(Rect2(0, 0, LIST_WIDTH, IconList.ROW_HEIGHT))
	add_child(_list_panel)
	_list = IconList.new(Vector2.ONE * LIST_PADDING, LIST_WIDTH - LIST_PADDING * 2, CHOICE_ROWS)
	_list_panel.add_child(_list)


func _add_label(at: Vector2, color := UiStyle.COLOR_INK) -> Label:
	var label := UiStyle.make_label("", color)
	label.position = at
	add_child(label)
	return label
