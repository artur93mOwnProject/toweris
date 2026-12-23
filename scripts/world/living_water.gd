class_name LivingWater
extends Sprite2D
## Żywa woda na mapie (shaders/living_water.gdshader): leży nad kafelkami wody, pod pomostem, mostem i postaciami.
## Tekstura to maska wody wypalona przez generator mapy (WaterMask), nie obrazek.

const NO_FALL := Vector2(-1000, -1000)

## Gdzie wodospad wpada do wody (piksele mapy): stąd rozchodzą się kręgi. NO_FALL = brak wodospadu.
@export var fall_px := NO_FALL


func _ready() -> void:
	if fall_px == NO_FALL:
		return
	material = material.duplicate()  # materiał jest wspólny dla map, a wodospad ma tylko ta
	(material as ShaderMaterial).set_shader_parameter("fall_px", fall_px)
