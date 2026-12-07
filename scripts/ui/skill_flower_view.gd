class_name SkillFlowerView
extends Control
## Rysunek kwiatu umiejętności (szkic A): środek to gatunek bloomu, 5 płatków-ról, 4 pierścienie etapów
## i miejsca na umiejętności. Znana: kółko w kolorze płatka z kropkami rangi, pełne i z jasnym środkiem, gdy
## wzięta do walki, wyblakłe, gdy odłożona; u nauczyciela: obrys;
## zamknięta: szara kropka. Wybrane miejsce ma złoty pierścień. Kwiat obraca się tak, żeby płatek nr `turn`
## był na górze (ułamek w trakcie obrotu). Tylko rysuje; stan i wejście są w SkillTreeMenu.

const RING_RADII := [32.0, 48.0, 64.0, 80.0]  ## odległość miejsc od środka na kolejnych etapach (piksele)
const PETAL_TIP := 96.0
const PETAL_WIDTH := 0.5  ## połowa szerokości płatka (radiany) w jego najszerszym miejscu
const PETAL_WIDE_AT := 60.0
const SIDE_SPREAD := 9.0  ## lewe i prawe miejsce tyle pikseli od osi płatka
const NODE_RADIUS := 6.0
const CENTER_RADIUS := 14.0
const NAME_GAP := 8.0  ## nazwa płatka tyle pikseli za czubkiem
const NAME_SIZE := Vector2(60, 13)
const COLOR_RING := Color("a89478")
const COLOR_CENTER := Color("ffaa50")  ## bohater: „chyba ogień” (słońce ujawni się później)
const COLOR_SELECTED := Color("ffd24d")
const SET_ASIDE_FADE := 0.55  ## odłożona umiejętność: tyle koloru płatka ustępuje tłu okna
const PREPARED_DOT := 2.0  ## jasny środek umiejętności wziętej do walki (piksele)

var user: Battler
var tree: SkillTree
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
	var across := dir.orthogonal() * (SIDE_SPREAD if side == 0 else -SIDE_SPREAD)  # 0 = lewa przy płatku na górze
	return (dir * (RING_RADII[stage] + 4.0) + across).round()


## Umiejętność w danym miejscu kwiatu albo null (pierścień bez umiejętności w danych).
func slot_at(index: int, stage: int, side: int) -> SkillTreeSlot:
	for slot in tree.slots:
		if slot.skill.petal == Petal.ORDER[index] and slot.stage == stage and slot.side == side:
			return slot
	return null


func _place_names() -> void:
	var c := size / 2.0
	for i in _names.size():
		var at := c + petal_dir(i, turn) * (PETAL_TIP + NAME_GAP)
		_names[i].position = (at - NAME_SIZE / 2.0).round()


func _draw() -> void:
	var c := (size / 2.0).round()
	for radius: float in RING_RADII:
		draw_arc(c, radius, 0, TAU, 48, COLOR_RING, 1.0)
	for i in Petal.ORDER.size():
		_draw_petal(c, i)
	for i in Petal.ORDER.size():
		for stage in RING_RADII.size():
			for side in 2:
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
	var slot := slot_at(index, stage, side)
	var color: Color = Petal.COLORS[Petal.ORDER[index]]
	var state := SkillTreeRules.state(user, slot) if slot else SkillTreeRules.State.LOCKED
	match state:
		SkillTreeRules.State.KNOWN:
			var prepared := user.skills.is_prepared(slot.skill)
			draw_circle(at, NODE_RADIUS + 1, UiStyle.COLOR_INK)
			draw_circle(at, NODE_RADIUS, color if prepared else color.lerp(UiStyle.COLOR_WINDOW, SET_ASIDE_FADE))
			if prepared:
				draw_circle(at, PREPARED_DOT, UiStyle.COLOR_WINDOW)
			var rank := user.skills.rank(slot.skill)
			for r in SkillLoadout.MAX_RANK:
				var dot := Rect2(at + Vector2(-5 + r * 4, NODE_RADIUS + 2), Vector2(2, 2))
				draw_rect(dot, COLOR_SELECTED if r < rank else COLOR_RING)
		SkillTreeRules.State.TEACHER:
			draw_circle(at, NODE_RADIUS, UiStyle.COLOR_WINDOW)
			draw_arc(at, NODE_RADIUS - 1, 0, TAU, 24, color, 2.0)
		_:
			draw_circle(at, NODE_RADIUS - 2, COLOR_RING)
	if Vector3i(index, stage, side) == selected:
		draw_arc(at, NODE_RADIUS + 3, 0, TAU, 24, COLOR_SELECTED, 2.0)
