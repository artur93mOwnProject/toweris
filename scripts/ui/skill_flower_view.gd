class_name SkillFlowerView
extends Control
## Rysunek kwiatu umiejętności (szkic A): środek to gatunek bloomu, 5 płatków-ról, 4 pierścienie etapów
## i miejsca na umiejętności. Znana: pełne kółko w kolorze płatka z kropkami rangi; u nauczyciela: obrys;
## zamknięta: szara kropka. Wybrane miejsce ma złoty pierścień. Tylko rysuje; stan daje SkillTreeMenu.

const RING_RADII := [32.0, 48.0, 64.0, 80.0]  ## odległość miejsc od środka na kolejnych etapach (piksele)
const PETAL_TIP := 96.0
const PETAL_WIDTH := 0.5  ## połowa szerokości płatka (radiany) w jego najszerszym miejscu
const PETAL_WIDE_AT := 60.0
const SIDE_SPREAD := 9.0  ## lewe i prawe miejsce tyle pikseli od osi płatka
const NODE_RADIUS := 6.0
const CENTER_RADIUS := 14.0
const COLOR_RING := Color("a89478")
const COLOR_CENTER := Color("ffaa50")  ## bohater: „chyba ogień” (słońce ujawni się później)
const COLOR_SELECTED := Color("ffd24d")

var user: Battler
var tree: SkillTree
var selected: SkillTreeSlot


## Kierunek płatka nr `index` (Petal.ORDER), od góry zgodnie z ruchem wskazówek zegara.
static func petal_dir(index: int) -> Vector2:
	return Vector2.UP.rotated(TAU * index / Petal.ORDER.size())


## Środek miejsca na pierścieniu `stage` po stronie `side` płatka nr `index` (względem środka kwiatu).
static func slot_position(index: int, stage: int, side: int) -> Vector2:
	var dir := petal_dir(index)
	var across := dir.orthogonal() * (SIDE_SPREAD if side == 1 else -SIDE_SPREAD)
	return (dir * (RING_RADII[stage] + 4.0) + across).round()


func _draw() -> void:
	var c := size / 2.0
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
	var dir := petal_dir(index)
	var color: Color = Petal.COLORS[Petal.ORDER[index]]
	var points := PackedVector2Array([c, c + dir.rotated(-PETAL_WIDTH) * PETAL_WIDE_AT, c + dir * PETAL_TIP,
			c + dir.rotated(PETAL_WIDTH) * PETAL_WIDE_AT])
	draw_colored_polygon(points, UiStyle.COLOR_WINDOW.lerp(color, 0.25))
	points.append(c)
	draw_polyline(points, color, 1.0)


## Miejsce z danych kwiatu albo pusta szara kropka (pierścień bez umiejętności w danych).
func _draw_slot(c: Vector2, index: int, stage: int, side: int) -> void:
	var at := c + slot_position(index, stage, side)
	var slot := _slot_at(Petal.ORDER[index], stage, side)
	var color: Color = Petal.COLORS[Petal.ORDER[index]]
	var state := SkillTreeRules.state(user, slot) if slot else SkillTreeRules.State.LOCKED
	match state:
		SkillTreeRules.State.KNOWN:
			draw_circle(at, NODE_RADIUS + 1, UiStyle.COLOR_INK)
			draw_circle(at, NODE_RADIUS, color)
			var rank := user.skills.rank(slot.skill)
			for r in SkillLoadout.MAX_RANK:
				var dot := Rect2(at + Vector2(-5 + r * 4, NODE_RADIUS + 2), Vector2(2, 2))
				draw_rect(dot, COLOR_SELECTED if r < rank else COLOR_RING)
		SkillTreeRules.State.TEACHER:
			draw_circle(at, NODE_RADIUS, UiStyle.COLOR_WINDOW)
			draw_arc(at, NODE_RADIUS - 1, 0, TAU, 24, color, 2.0)
		_:
			draw_circle(at, NODE_RADIUS - 2, COLOR_RING)
	if slot and slot == selected:
		draw_arc(at, NODE_RADIUS + 3, 0, TAU, 24, COLOR_SELECTED, 2.0)


func _slot_at(petal: Petal.Kind, stage: int, side: int) -> SkillTreeSlot:
	for slot in tree.slots:
		if slot.skill.petal == petal and slot.stage == stage and slot.side == side:
			return slot
	return null
