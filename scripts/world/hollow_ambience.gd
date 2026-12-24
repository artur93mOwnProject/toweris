class_name HollowAmbience
extends Node2D
## Klimat sztolni: półmrok, iskry bursztynu w powietrzu i krąg ciepłego światła, który niesie bohater
## (jego bloom ognia). Krąg ma ditherowane progi i idzie po całych pikselach.
## Na czas walki półmrok się rozjaśnia: tło walki samo przyciemnia mapę.

const GLOW_RISE := Vector2(0, -10)  ## środek światła na piersi bohatera

const FADE_TIME := 0.4

@onready var _dusk: CanvasModulate = $Dusk
@onready var _dusk_color := _dusk.color
@onready var _glow: Sprite2D = $BloomGlow
@onready var _motes: CPUParticles2D = $Motes


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # walka zatrzymuje świat, a światło ma się zmienić
	var map := get_parent() as FloorMap
	if map:
		map.battle_started.connect(func(_monster: Monster) -> void: _fade_dusk(Color.WHITE))
		map.battle_finished.connect(func(_monster: Monster, _result: Battle.Result) -> void: _fade_dusk(_dusk_color))
	var ground := get_parent().get_node_or_null("Ground") as TileMapLayer
	if ground == null:
		return
	var rect := AmbienceLayout.map_rect_px(ground.get_used_rect())
	_motes.position = rect.get_center()
	_motes.emission_rect_extents = rect.size / 2.0


func _process(_delta: float) -> void:
	var hero := get_tree().get_first_node_in_group("hero") as Node2D
	_glow.visible = hero != null and hero.is_visible_in_tree()
	if hero:
		_glow.position = (hero.position + GLOW_RISE).round()


func _fade_dusk(color: Color) -> void:
	create_tween().tween_property(_dusk, "color", color, FADE_TIME)
