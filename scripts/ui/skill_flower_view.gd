class_name SkillFlowerView
extends Control
## Rysunek kwiatu umiejętności (szkic A): środek to gatunek bloomu, 5 płatków-ról, 4 pierścienie etapów.
## Na pierścieniach płatka stoją ikony umiejętności włożonych w miejsca (SkillLoadout.at), wszystkie biorą udział
## w walce; kropki na dole ikony to ranga. Wolne miejsce na otwartym etapie to puste gniazdo, pierścień wyższego
## etapu bloomu: zamknięty pączek. Wybrane miejsce ma pulsującą złotą
## ramkę. Kwiat obraca się tak, żeby płatek nr `turn` był na górze (ułamek w trakcie obrotu). Tylko rysuje;
## stan i wejście są w FlowerPage.

const RING_RADII := [32.0, 48.0, 64.0, 80.0]  ## odległość miejsc od środka na kolejnych etapach (piksele)
const PETAL_TIP := 96.0
const PETAL_START := 10.0
const PETAL_WIDTH := 25.0  ## połowa szerokości płatka (piksele) w jego najszerszym miejscu
const RESTING := 0.42  ## tyle papieru w kolorze płatków, które nie są wybrane
const SIDE_SPREAD := 9.0  ## lewe i prawe miejsce tyle pikseli od osi płatka
const SLOT := 16.0  ## bok ikony w miejscu
const SPECIAL_RADIUS := 13.0  ## romb za miejscem umiejętności specjalnej
const PULSE_TIME := 0.9  ## złota ramka rośnie i maleje o piksel
const COLOR_SPECIAL := Color("c98a1a")
const CENTER_RADIUS := 14.0
const NAME_GAP := 8.0  ## nazwa płatka tyle pikseli za czubkiem
const NAME_LIFT := 14.0  ## nazwa płatka z boku stoi nad czubkiem, żeby nie zasłaniać miejsca specjalnego
const NAME_SIZE := Vector2(60, UiStyle.LINE_HEIGHT)
const COLOR_RING := Color("a89478")
const COLOR_SELECTED := Color("ffd24d")

var user: Battler
var turn := 0.0:  ## płatek na górze (Petal.ORDER), ułamek w trakcie obrotu
	set(value):
		turn = value
		_place_names()
		queue_redraw()
var selected := Vector3i(0, 0, 0)  ## wybrane miejsce: płatek, pierścień, strona

var _names: Array[Label] = []


func _ready() -> void:
	for petal in Petal.ORDER:
		var label := UiStyle.make_label(tr(Petal.NAMES[petal]), Petal.COLORS[petal])
		UiStyle.add_outline(label, 2)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size = NAME_SIZE
		add_child(label)
		_names.append(label)
	_place_names()


## Kierunek płatka nr `index` przy obrocie `turn` (płatek `turn` na górze, kolejne zgodnie z zegarem).
static func petal_dir(index: int, turn: float) -> Vector2:
	return Vector2.UP.rotated(TAU * (index - turn) / Petal.ORDER.size())


## Środek miejsca na pierścieniu `stage` po stronie `side` płatka nr `index` (względem środka kwiatu).
static func slot_position(index: int, stage: int, side: int, turn: float) -> Vector2:
	var dir := petal_dir(index, turn)
	var spread := SIDE_SPREAD if side == 0 else -SIDE_SPREAD  # 0 = lewa przy płatku na górze
	var across := dir.orthogonal() * (spread if SkillLoadout.RING_SLOTS[stage] > 1 else 0.0)
	return (dir * (RING_RADII[stage] + 4.0) + across).round()


## Czy pierścień `stage` jest już otwarty (etap bloomu postaci).
func is_open(stage: int) -> bool:
	return stage <= user.bloom_stage


func _place_names() -> void:
	var c := size / 2.0
	for i in _names.size():
		var dir := petal_dir(i, turn)
		var at := c + dir * (PETAL_TIP + NAME_GAP) + Vector2.UP * NAME_LIFT * clampf(1.6 - 2.0 * absf(dir.y), 0.0, 1.0)
		_names[i].position = (at - NAME_SIZE / 2.0).round()


func _process(_delta: float) -> void:
	queue_redraw()  # pulsowanie wybranego miejsca


func _draw() -> void:
	var c := (size / 2.0).round()
	for i in Petal.ORDER.size():
		if i != selected.x:
			_draw_petal(c, i)
	_draw_petal(c, selected.x)  # wybrany płatek leży na sąsiednich
	for i in Petal.ORDER.size():
		for stage in RING_RADII.size():
			for side in SkillLoadout.RING_SLOTS[stage]:
				_draw_slot(c, i, stage, side)
	var bloom := user.stats.bloom_color
	draw_circle(c, CENTER_RADIUS + 1, bloom.darkened(0.65))
	draw_circle(c, CENTER_RADIUS - 1, bloom.darkened(0.1))
	draw_circle(c + Vector2(-2, -3), CENTER_RADIUS - 6, bloom.lightened(0.3))
	draw_rect(Rect2(c + Vector2(-6, -8), Vector2(3, 2)), Color.WHITE)


func _draw_petal(c: Vector2, index: int) -> void:
	var color: Color = Petal.COLORS[Petal.ORDER[index]]
	if index != selected.x:
		color = color.lerp(UiStyle.COLOR_WINDOW, RESTING)
	PetalShape.paint(self, c, petal_dir(index, turn), PETAL_START, PETAL_TIP, PETAL_WIDTH, color)


func _draw_slot(c: Vector2, index: int, stage: int, side: int) -> void:
	var at := c + slot_position(index, stage, side, turn)
	var skill := user.skills.at(Petal.ORDER[index], stage, side)
	var color: Color = Petal.COLORS[Petal.ORDER[index]]
	var tile := Rect2(at - Vector2.ONE * SLOT / 2.0, Vector2.ONE * SLOT)
	if stage == SkillLoadout.SPECIAL_RING:
		_draw_special_frame(at)
	if skill:
		draw_texture(skill.icon, tile.position)
		var rank := user.skills.rank(skill)
		for r in SkillLoadout.MAX_RANK:
			var dot := Rect2(at + Vector2(-5 + r * 4, SLOT / 2.0 - 3), Vector2(2, 2))
			draw_rect(dot.grow(1), UiStyle.COLOR_OUTLINE)
			draw_rect(dot, COLOR_SELECTED if r < rank else COLOR_RING)
	elif is_open(stage):
		_draw_socket(tile.grow(-1), color)
	else:
		draw_rect(Rect2(at - Vector2(2, 3), Vector2(4, 6)), color.darkened(0.5))
		draw_rect(Rect2(at - Vector2(3, 2), Vector2(6, 4)), color.darkened(0.5))
		draw_rect(Rect2(at - Vector2(1, 2), Vector2(1, 2)), color.lightened(0.4))
	if Vector3i(index, stage, side) == selected:
		var pulse := 1 if fmod(Time.get_ticks_msec() / 1000.0, PULSE_TIME) < PULSE_TIME / 2.0 else 2
		draw_rect(tile.grow(pulse + 0.5), UiStyle.COLOR_OUTLINE, false, 3.0)
		draw_rect(tile.grow(pulse + 0.5), COLOR_SELECTED, false, 1.0)


## Puste gniazdo: zagłębienie w płatku, w które wkłada się umiejętność.
func _draw_socket(tile: Rect2, color: Color) -> void:
	draw_rect(tile, color.darkened(0.55))
	draw_rect(tile.grow(-1), color.lerp(UiStyle.COLOR_WINDOW, 0.7))
	draw_rect(Rect2(tile.position + Vector2.ONE, Vector2(tile.size.x - 2, 2)), color.lerp(UiStyle.COLOR_WINDOW, 0.35))


## Miejsce na umiejętność specjalną wyróżnia złoty romb za gniazdem.
func _draw_special_frame(at: Vector2) -> void:
	for layer: Array in [[SPECIAL_RADIUS + 2.0, UiStyle.COLOR_OUTLINE], [SPECIAL_RADIUS, COLOR_SPECIAL], [SPECIAL_RADIUS - 2.0, COLOR_SELECTED]]:
		var points := PackedVector2Array()
		for dir: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
			points.append(at + dir * layer[0])
		draw_colored_polygon(points, layer[1])
