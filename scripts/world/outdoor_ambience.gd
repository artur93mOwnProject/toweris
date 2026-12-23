class_name OutdoorAmbience
extends Node2D
## Klimat pleneru: ciepłe światło dnia (CanvasModulate), cienie chmur sunące po mapie,
## poświata słońca z rogu ekranu, pyłki unoszące się w powietrzu i (na wybranych mapach) smugi słońca.
## Stawiamy jako dziecko mapy z warstwą Ground (scenes/world/ambience/outdoor_ambience.tscn);
## efekty same dopasowują się do rozmiaru mapy. Rysowane nad światem, pod interfejsem (CanvasLayer).

## Skośne smugi słońca (np. nad stawem).
@export var sun_shafts := false

@onready var _clouds: ColorRect = $CloudShadows
@onready var _glow: ColorRect = $SunGlow
@onready var _shafts: ColorRect = $SunShafts
@onready var _pollen: CPUParticles2D = $Pollen


func _ready() -> void:
	var ground := get_parent().get_node_or_null("Ground") as TileMapLayer
	if ground == null:
		return
	var rect := AmbienceLayout.map_rect_px(ground.get_used_rect())
	for overlay: ColorRect in [_clouds, _glow, _shafts]:
		overlay.position = rect.position
		overlay.size = rect.size
	(_clouds.material as ShaderMaterial).set_shader_parameter("map_size", rect.size)
	(_shafts.material as ShaderMaterial).set_shader_parameter("map_size", rect.size)
	_shafts.visible = sun_shafts
	_pollen.position = rect.get_center()
	_pollen.emission_rect_extents = rect.size / 2.0
	_pollen.amount = AmbienceLayout.pollen_amount(rect)
	_pollen.restart()
