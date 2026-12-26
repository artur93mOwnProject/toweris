class_name BeamView
extends Node2D
## Rysuje promienie latarni sygnałowych: odcinki między lustrami na wysokości soczewki, z drobinami kurzu w świetle.

const HEIGHT := Vector2(0, -15)  ## soczewka i środek lustra nad kratką
const HALO := Color(1.0, 0.72, 0.25, 0.22)
const BODY := Color(1.0, 0.82, 0.4, 0.5)
const CORE := Color(1.0, 0.96, 0.78, 0.9)
const COLORS: Array[Color] = [HALO, BODY, CORE]
const WIDTHS: Array[int] = [9, 5, 1]
const SPOT := 3  ## plamka na ścianie, gdzie promień się kończy
const DUST_GAP := 26.0  ## odstęp drobin (piksele)
const DUST_SPEED := 9.0
const DUST_SWAY := 3.0

var _beams: Array[Array] = []
var _clock := 0.0


func _ready() -> void:
	z_index = 49  # nad postaciami, pod iskrami
	var bright := CanvasItemMaterial.new()
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	bright.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = bright
	Game.flag_set.connect(_on_flag_set)
	_refresh.call_deferred()  # lustra i latarnie mogą być na mapie dalej


func _process(delta: float) -> void:
	_clock += delta
	visible = get_tree().get_node_count_in_group("battles") == 0  # w walce promień przecinałby arenę
	if not _beams.is_empty():
		queue_redraw()


func _on_flag_set(_flag: String) -> void:
	_refresh.call_deferred()


func _refresh() -> void:
	var ground := get_parent().get_node("Ground") as TileMapLayer
	var walls := get_parent().get_node("Obstacles") as TileMapLayer
	_beams = PuzzleMap.light(get_tree(), ground, walls).beams
	queue_redraw()


func _draw() -> void:
	for beam in _beams:
		var from: Vector2i = beam[0]
		for i in range(1, beam.size()):
			var here: Vector2i = beam[i]
			if i == beam.size() - 1 or beam[i + 1] - here != here - beam[i - 1]:
				_draw_part(Grid.to_position(from) + HEIGHT, Grid.to_position(here) + HEIGHT)
				from = here


func _draw_part(from: Vector2, to: Vector2) -> void:
	for i in WIDTHS.size():
		var half := Vector2.ONE * floorf(WIDTHS[i] / 2.0)
		draw_rect(Rect2(from.min(to) - half, (to - from).abs() + half * 2.0 + Vector2.ONE), COLORS[i])
	draw_rect(Rect2(to - Vector2.ONE * SPOT, Vector2.ONE * (SPOT * 2 + 1)), BODY)
	var along := (to - from).normalized()
	var length := from.distance_to(to)
	var at := fmod(_clock * DUST_SPEED, DUST_GAP)
	while at < length:
		var sway := Vector2(along.y, along.x) * sin(_clock * 1.7 + at * 0.4) * DUST_SWAY
		draw_rect(Rect2((from + along * at + sway).round(), Vector2.ONE), CORE)
		at += DUST_GAP
