class_name BattleClip
extends Resource
## Animacja efektu w walce (data/effects/*.tres): pasek klatek rysowany przed postacią i drugi za nią
## (np. płomienie wokół bohatera). Robi je tools/art/import_skill_effects.py.

@export var front: Texture2D  ## klatki obok siebie, przed postacią
@export var behind: Texture2D  ## to samo za postacią; oba paski są opcjonalne
@export var frames := 1
@export var fps := 12.0
@export var anchor := Vector2i.ZERO  ## piksel klatki, który staje na postaci (stopy) albo na torze pocisku
@export var loops := 1  ## ile razy zagrać całość
@export var tint := Color.WHITE  ## kolor nałożony na klatki: ten sam rysunek dla innej umiejętności
@export var grounded := true  ## true = zaczepiony o stopy postaci, false = o jej środek (pociski)


## Jednoklatkowy klips z obrazka (np. ikona rzucanego kamienia), zaczepiony na środku.
static func from_texture(texture: Texture2D) -> BattleClip:
	var clip := BattleClip.new()
	clip.front = texture
	clip.anchor = Vector2i(texture.get_size() / 2.0)
	clip.grounded = false
	return clip


## Ile sekund gra całość.
func length() -> float:
	return frames * loops / fps


## Klatka po `age` sekundach (animacja w kółko).
func frame_at(age: float) -> int:
	return floori(age * fps) % frames
