class_name SparkView
extends Node2D
## Iskry i korzeń na polu walki z bossem: płomyki krążą tam, gdzie płoną (bohater, boss, korzeń).

const ROOT_FOOT := 7  ## piksele od punktu korzenia do jego podstawy
const ROOT_BEHIND := -1  ## korzeń pod walczącymi (warstwa efektów jest nad nimi)
const LASH_TIME := 0.12
const TIRED := Color(0.45, 0.42, 0.42)

var _field: SparkField
var _hero: BattleActor
var _boss: BattleActor
var _root := Sprite2D.new()
var _clock := 0.0


func _init(field: SparkField, hero: BattleActor, boss: BattleActor) -> void:
	_field = field
	_hero = hero
	_boss = boss


func _ready() -> void:
	name = "Sparks"
	_root.name = "Root"
	_root.texture = _field.arena.root_texture
	_root.centered = false
	_root.region_enabled = true
	_root.z_as_relative = false
	_root.z_index = BattleStage.ACTOR_Z + ROOT_BEHIND
	_root.position = _hero.feet().lerp(_boss.feet(), 0.5).round()
	add_child(_root)
	_rise(1.0)


func root_spot() -> Vector2:
	return _root.global_position


func _process(delta: float) -> void:
	_clock += delta
	_root.modulate = TIRED if _field.root_rest() > 0 else Color.WHITE
	queue_redraw()


## Korzeń odskakuje od ognia w ziemię i zaraz wyrasta z powrotem.
func lash() -> void:
	var tween := create_tween()
	tween.tween_method(_rise, 1.0, 0.0, LASH_TIME)
	tween.tween_method(_rise, 0.0, 1.0, LASH_TIME * 2.0)
	await tween.finished


func _rise(share: float) -> void:
	var size := _root.texture.get_size()
	var height := roundf(size.y * share)
	_root.visible = height > 0.0
	_root.region_rect = Rect2(0, 0, size.x, height)
	_root.offset = Vector2(-roundf(size.x / 2.0), ROOT_FOOT - height)


func _draw() -> void:
	var centers: Dictionary[SparkField.Place, Vector2] = {
		SparkField.Place.HERO: _hero.feet(), SparkField.Place.FOE: _boss.feet(), SparkField.Place.ROOT: root_spot(),
	}
	for place in centers:
		for i in _field.count(place):
			SparkOrbit.draw_spark(self, to_local(centers[place]) + SparkOrbit.orbit_spot(_clock, i))
