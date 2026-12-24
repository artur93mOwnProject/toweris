class_name BattleEffects
extends Node
## Efekty trafień w walce na mapie (tylko wygląd, bez reguł walki): błysk trafionego, odrzut, cięcie
## i iskra, wstrząs kamery, podskakująca liczba obrażeń, znikanie pokonanego potwora ditheringiem.
## Rysuje w `fx_root` (węzeł na mapie nad wszystkim); ruchy liczy HitMotion, shader: shaders/battle_hit.gdshader.

const HIT_MATERIAL := preload("res://data/materials/battle_hit.tres")
const FRAMES := preload("res://data/sprites/battle_effects.tres")  ## animacje „slash” i „spark”
const FLASH_TIME := 0.08  ## jak długo trafiony świeci na biało (jedno mignięcie)
const RECOIL_TIME := 0.06
const SHAKE_STEP := 0.04  ## sekundy na jedno przesunięcie kamery
const DISSOLVE_TIME := 0.5
const NUMBER_HOLD := 0.35  ## liczba stoi po podskokach, zanim zniknie
const NUMBER_WIDTH := 32.0  ## napis liczby wyśrodkowany w tej szerokości
const NUMBER_LIFT := 8.0  ## środek liczby tyle pikseli nad środkiem postaci: liczba stoi na ciele, pod znacznikiem
const COLOR_BLOCKED := Color("b8c0d8")  ## 0 przy odbiciu od pancerza
const COLOR_SKILL := Color("ffe066")  ## obrażenia z umiejętności
const COLOR_HEAL := Color("8ee06a")  ## przywrócone HP

var fx_root: Node2D
var camera: CameraDirector


## Trafienie: cięcie (bohater) albo iskra (potwór i odbicie), błysk i odrzut w kierunku ciosu `toward`.
## Cios z żywiołem ma cięcie i błysk w jego kolorze i sypie iskrami (ElementBurst).
func hit(target: BattleActor, toward: Vector2, kind: StringName, strong: bool,
		element := Element.Kind.NONE) -> void:
	var color: Color = Element.COLORS.get(element, Color.WHITE)
	_play_frames(target, kind, toward, color)
	if Element.COLORS.has(element):
		var burst := ElementBurst.new(element)
		burst.position = target.center().round()
		fx_root.add_child(burst)
	_recoil(target, toward, strong)
	await _flash(target, color)


## Wstrząs kamery (np. umiejętność); `strength` w pikselach, kamera wraca na swoje miejsce.
func shake(strength: int) -> void:
	if camera == null:
		return
	await camera.shake(HitMotion.shake_offsets(strength), SHAKE_STEP)


## Liczba na postaci: podskakuje (HitMotion.number_height), stoi chwilę i znika. Wyskakuje ze środka grafiki,
## a nie znad głowy, bo nad głową potwora stoi znacznik (BattlerTag) z nazwą i paskiem HP.
func number(target: BattleActor, value: int, color: Color) -> void:
	var label := UiStyle.make_label(str(value), color)
	UiStyle.add_outline(label)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size.x = NUMBER_WIDTH
	var height := label.get_minimum_size().y
	var base := (target.center() - Vector2(NUMBER_WIDTH / 2.0, NUMBER_LIFT + height / 2.0)).round()
	label.position = base
	fx_root.add_child(label)
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void: label.position.y = base.y - HitMotion.number_height(t),
			0.0, HitMotion.NUMBER_TIME, HitMotion.NUMBER_TIME)
	tween.tween_interval(NUMBER_HOLD)
	tween.tween_property(label, "modulate:a", 0.0, 0.15)
	tween.tween_callback(label.queue_free)


## Pokonany potwór: błysk, potem znika ditheringiem (piksel po pikselu, bez półprzezroczystości).
func dissolve(target: BattleActor) -> void:
	var material := _hit_material(target)
	var tween := create_tween()
	tween.tween_property(material, "shader_parameter/flash", 1.0, 0.0)
	tween.tween_interval(FLASH_TIME)
	tween.tween_property(material, "shader_parameter/flash", 0.0, 0.0)
	tween.tween_property(material, "shader_parameter/dissolve", 1.0, DISSOLVE_TIME)
	await tween.finished
	target.node.hide()


func _flash(target: BattleActor, color := Color.WHITE) -> void:
	var previous := target.visual.material  # np. połysk pancerza; wraca po błysku
	var material := _hit_material(target)
	material.set_shader_parameter("flash_color", color)
	var tween := create_tween()
	tween.tween_property(material, "shader_parameter/flash", 1.0, 0.0)
	tween.tween_interval(FLASH_TIME)
	tween.tween_property(material, "shader_parameter/flash", 0.0, 0.0)
	await tween.finished
	target.visual.material = previous


func _hit_material(target: BattleActor) -> ShaderMaterial:
	var material := HIT_MATERIAL.duplicate() as ShaderMaterial  # własny dla każdego trafienia
	target.visual.material = material
	return material


func _recoil(target: BattleActor, toward: Vector2, strong: bool) -> void:
	var home := target.node.position
	var tween := create_tween()
	tween.tween_property(target.node, "position", home + Vector2(HitMotion.knockback(toward, strong)), RECOIL_TIME)
	tween.tween_property(target.node, "position", home, RECOIL_TIME * 2.0)


## Animacja efektu na środku postaci; znika sama po ostatniej klatce. Cięcie odbite w stronę ciosu.
func _play_frames(target: BattleActor, kind: StringName, toward: Vector2, color: Color) -> void:
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = FRAMES
	fx.modulate = color
	fx.position = target.center().round()
	fx.flip_h = kind == &"slash" and toward.x > 0.0
	fx_root.add_child(fx)
	fx.play(kind)
	fx.animation_finished.connect(fx.queue_free)
