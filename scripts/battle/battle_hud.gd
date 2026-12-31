class_name BattleHud
extends Node
## Wszystko, co walka pokazuje na ekranie (bez reguł): karty drużyny w prawym dolnym rogu (PartyCard),
## znaczniki nad potworami (BattlerTag), kolejka tur u góry (TurnOrderBar), kwiat komend (FlowerMenu),
## wybór celu (TargetSelect) i komunikaty (MessageBox). Battle mówi, co pokazać; HUD sam nie zmienia stanu walki.
## Użycie: build() gdy znane są drużyny i scena, potem refresh(), show_turn(), choose(), pick_target(),
## flash_hp(), say(), close(). Sygnał `skill_hovered`: gracz przegląda listę umiejętności (show_hints).

signal skill_hovered(skill: Skill)

const ORDER_TOP := 6.0
const CARD_MARGIN := Vector2(8, 6)  ## karty drużyny od prawego dolnego rogu
const SPEED_POS := Vector2(440, 4)  ## tempo walki: prawy górny róg
const CARD_GAP := 0.0  ## karty stoją ramka przy ramce, żeby nie wchodziły na walczących

## (skill: Skill) -> SkillCheck.Missing: warunki poza samą postacią, np. wspólnej techniki (DuoStrike).
var extra_check := Callable():
	set(value):
		extra_check = value
		_menu.extra_check = value

var _tags := {}  # Battler (potwór) -> BattlerTag
var _cards := {}  # Battler (bohater) -> PartyCard
var _menu: FlowerMenu
var _target_select: TargetSelect
var _order_bar: TurnOrderBar
var _message: MessageBox
var _speed: SpeedBadge


## Tworzy karty drużyny, znaczniki potworów (na warstwie efektów sceny), kolejkę tur, kwiat i okno komunikatów.
func build(party: Array[Battler], enemies: Array[Battler], stage: BattleStage) -> void:
	for enemy in enemies:
		add_tag(enemy, stage)
	var view := get_viewport().get_visible_rect().size
	for i in party.size():
		var card := PartyCard.create(party[i], party.size() > 1)
		card.position = card_position(view, i, party.size())
		add_child(card)
		_cards[party[i]] = card
	_order_bar = TurnOrderBar.new()
	_order_bar.position.y = ORDER_TOP
	add_child(_order_bar)
	_menu = FlowerMenu.new()
	add_child(_menu)
	_menu.skill_hovered.connect(skill_hovered.emit)
	_target_select = TargetSelect.new()
	add_child(_target_select)
	_message = MessageBox.new()
	add_child(_message)
	_speed = SpeedBadge.new(SpeedRule.Context.BATTLE)
	_speed.position = SPEED_POS
	add_child(_speed)


## Znacznik nad celem `target`; bez `shows_intent` tylko nazwa i pasek HP przy wyborze celu (korzenie, RootGrip).
func add_tag(target: Battler, stage: BattleStage, shows_intent := true) -> void:
	var tag := BattlerTag.new()
	stage.fx_root.add_child(tag)
	tag.setup(target, stage.actor(target), shows_intent)
	_tags[target] = tag


func remove_tag(target: Battler) -> void:
	_tags[target].queue_free()
	_tags.erase(target)


## Odświeża karty drużyny (`current` wybiera teraz komendę) i znaczniki potworów.
func refresh(current: Battler = null) -> void:
	for b: Battler in _cards:
		_cards[b].refresh(b == current)
	for b: Battler in _tags:
		_tags[b].refresh()


## Znak na kartach bohaterów, w których celują szykowane ciosy.
func mark_threatened(targets: Array[Battler]) -> void:
	for b: Battler in _cards:
		_cards[b].threatened = targets.has(b)


## Kolejka tur rundy (`order`, głowy z `heads`) z zaznaczonym `current`; karta bohatera, którego tura.
func show_turn(order: Array[Battler], heads: Dictionary, current: Battler) -> void:
	_order_bar.show_round(order, heads, current)
	refresh(current if _cards.has(current) else null)


## Kwiat komend dla `member`; zwraca [klucz komendy, umiejętność, przedmiot albo null]. `cursor_on`: płatek na start.
func choose(member: Battler, inventory: Inventory, can_flee: bool, cursor_on := "") -> Array:
	refresh(member)
	_menu.open(member, inventory, can_flee, cursor_on)
	return await _menu.chosen


## Cel ciosu spośród stojących `enemies`, wybierany od lewej do prawej na ekranie (w kolumnie z góry); null = gracz wrócił do kwiatu.
## Przy jednym celu nie pyta. `extra`: cele poza potworami, np. korzenie na partnerze. `hints`: odkryta słabość albo odporność celu (Battler -> Element.Affinity).
func pick_target(enemies: Array[Battler], hints := {}, extra: Array[Battler] = []) -> Battler:
	var order: Array[Battler] = enemies.duplicate()
	order.sort_custom(func(a: Battler, b: Battler) -> bool: return _reads_before(_tags[a].actor.feet(), _tags[b].actor.feet()))
	order.append_array(extra)  # na końcu, żeby kursor nie zaczynał od nich
	var picker := TargetPicker.new(order)
	if not picker.needs_choice():
		return picker.current()
	_message.show_text(tr("BATTLE_PICK_TARGET"))
	_target_select.open(picker, _tags, hints)
	var target: Battler = await _target_select.picked
	_message.hide()
	return target


## Nazwy potworów z odkrytą słabością albo odpornością (`hints`: Battler -> Element.Affinity) na czas
## przeglądania umiejętności; pusty słownik chowa nazwy.
func show_hints(hints: Dictionary) -> void:
	for b: Battler in _tags:
		_tags[b].show_details(hints.has(b), hints.get(b, Element.Affinity.NORMAL))


## Pasek HP nad potworem `battler` na chwilę (po trafieniu); bohaterowie mają HP na kartach.
func flash_hp(battler: Battler) -> void:
	if _tags.has(battler):
		_tags[battler].flash_bar()


## Komunikat u góry; z `hold` > 0 czeka tyle sekund i go chowa.
func say(text: String, hold := 0.0) -> void:
	_message.show_text(text)
	if hold > 0.0:
		await get_tree().create_timer(hold).timeout
		_message.hide()


func hide_message() -> void:
	_message.hide()


func hide_order() -> void:
	_order_bar.hide()


## Koniec walki: znika wszystko (znaczniki na mapie znikną razem z warstwą efektów).
func close() -> void:
	_message.hide()
	_order_bar.hide()
	_menu.hide()
	_speed.hide()
	for card: PartyCard in _cards.values():
		card.hide()
	for tag: BattlerTag in _tags.values():
		tag.hide()


## Czy postać ze stopami w `a` jest przed `b` w kolejności wyboru celu: od lewej, w tej samej kolumnie z góry.
static func _reads_before(a: Vector2, b: Vector2) -> bool:
	return a.x < b.x or (is_equal_approx(a.x, b.x) and a.y < b.y)


## Miejsce karty bohatera nr `index` z drużyny `count` osób: ostatnia w prawym dolnym rogu, wcześniejsze nad nią.
static func card_position(view: Vector2, index: int, count := 1) -> Vector2:
	var card := PartyCard.size_for(count > 1)
	return view - CARD_MARGIN - card - Vector2(0, (count - 1 - index) * (card.y + CARD_GAP))
