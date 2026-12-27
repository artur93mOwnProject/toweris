class_name SkillFlowerView
extends Control
## Rysunek kwiatu umiejętności (szkic A): środek to gatunek bloomu, 5 płatków-ról, 4 pierścienie etapów.
## Na pierścieniach płatka stoją umiejętności włożone w miejsca (SkillLoadout.at), wszystkie biorą udział
## w walce; kropki pod kółkiem to ranga. Wolne miejsce na otwartym etapie to pusty obrys, pierścień wyższego
## etapu bloomu: szara kropka. Wybrane miejsce ma złoty
## pierścień. Kwiat obraca się tak, żeby płatek nr `turn` był na górze (ułamek w trakcie obrotu). Tylko rysuje;
## stan i wejście są w FlowerPage.

const RING_RADII := [32.0, 48.0, 64.0, 80.0]  ## odległość miejsc od środka na kolejnych etapach (piksele)
const PETAL_TIP := 96.0
const PETAL_WIDTH := 0.5  ## połowa szerokości płatka (radiany) w jego najszerszym miejscu
const PETAL_WIDE_AT := 60.0
const SIDE_SPREAD := 9.0  ## lewe i prawe miejsce tyle pikseli od osi płatka
const NODE_RADIUS := 6.0
const SPECIAL_RADIUS := 10.0  ## romb za miejscem umiejętności specjalnej
const COLOR_SPECIAL := Color("c98a1a")
const CENTER_RADIUS := 14.0
const NAME_GAP := 8.0  ## nazwa płatka tyle pikseli za czubkiem
const NAME_LIFT := 14.0  ## nazwa płatka z boku stoi nad czubkiem, żeby nie zasłaniać miejsca specjalnego
const NAME_SIZE := Vector2(60, UiStyle.LINE_HEIGHT)
const COLOR_RING := Color("a89478")
const COLOR_CENTER := Color("ffaa50")  ## bohater: „chyba ogień” (słońce ujawni się później)
const COLOR_SELECTED := Color("ffd24d")
const EMPTY_FADE := 0.55  ## obrys wolnego miejsca: tyle koloru płatka ustępuje tłu okna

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


func _draw() -> void:
	var c := (size / 2.0).round()
	for radius: float in RING_RADII:
		draw_arc(c, radius, 0, TAU, 48, COLOR_RING, 1.0)
	for i in Petal.ORDER.size():
		_draw_petal(c, i)
	for i in Petal.ORDER.size():
		for stage in RING_RADII.size():
			for side in SkillLoadout.RING_SLOTS[stage]:
				_draw_slot(c, i, stage, side)
	draw_circle(c, CENTER_RADIUS + 1, UiStyle.COLOR_INK)
	draw_circle(c, CENTER_RADIUS, COLOR_CENTER)


func _draw_petal(c: Vector2, index: int) -> void:
	var dir := petal_dir(index, turn)
	var color: Color = Petal.COLORS[Petal.ORDER[index]]
	var points := PackedVector2Array([c, (c + dir.rotated(-PETAL_WIDTH) * PETAL_WIDE_AT).round(),
			(c + dir * PETAL_TIP).round(), (c + dir.rotated(PETAL_WIDTH) * PETAL_WIDE_AT).round()])
	draw_colored_polygon(points, UiStyle.COLOR_WINDOW.lerp(color, 0.25))
	points.append(c)
	draw_polyline(points, color, 1.0)


func _draw_slot(c: Vector2, index: int, stage: int, side: int) -> void:
	var at := c + slot_position(index, stage, side, turn)
	var skill := user.skills.at(Petal.ORDER[index], stage, side)
	var color: Color = Petal.COLORS[Petal.ORDER[index]]
	if stage == SkillLoadout.SPECIAL_RING:
		_draw_special_frame(at)
	if skill:
		draw_circle(at, NODE_RADIUS + 1, UiStyle.COLOR_INK)
		draw_circle(at, NODE_RADIUS, color)
		ElementMark.paint(self, at - (ElementMark.SIZE / 2.0).ceil(), skill.element)
		var rank := user.skills.rank(skill)
		for r in SkillLoadout.MAX_RANK:
			var dot := Rect2(at + Vector2(-5 + r * 4, NODE_RADIUS + 2), Vector2(2, 2))
			draw_rect(dot, COLOR_SELECTED if r < rank else COLOR_RING)
	elif is_open(stage):
		draw_circle(at, NODE_RADIUS, UiStyle.COLOR_WINDOW)
		draw_arc(at, NODE_RADIUS - 1, 0, TAU, 24, color.lerp(UiStyle.COLOR_WINDOW, EMPTY_FADE), 1.0)
	else:
		draw_circle(at, NODE_RADIUS - 2, COLOR_RING)
	if Vector3i(index, stage, side) == selected:
		draw_arc(at, NODE_RADIUS + 3, 0, TAU, 24, COLOR_SELECTED, 2.0)


## Miejsce na umiejętność specjalną wyróżnia złoty romb pod kółkiem.
func _draw_special_frame(at: Vector2) -> void:
	var points := PackedVector2Array()
	for dir: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
		points.append(at + dir * SPECIAL_RADIUS)
	draw_colored_polygon(points, UiStyle.COLOR_WINDOW)
	points.append(points[0])
	draw_polyline(points, COLOR_SPECIAL, 1.0)
