class_name IntroSlide
extends Resource
## Jeden kadr intro: obraz, tekst narratora (klucz tłumaczenia) i ruch kamery (powolne przybliżanie
## i przesuwanie, jak w anime). Kadr tytułowy pokazuje zamiast narracji duży napis `title`.

const TITLE_FADE_FROM := 0.15  ## ułamek kadru, w którym tytuł zaczyna się pojawiać
const TITLE_FADE_TO := 0.45

@export var texture: Texture2D
@export var text := ""  ## klucz tekstu narratora; pusty = bez napisu
@export var title := ""  ## klucz dużego napisu (np. tytuł gry)
@export var title_image: Texture2D  ## logo zamiast napisu `title` (rysowane 1:1)
@export var title_anchor := Vector2(0.5, 0.75)  ## środek tytułu jako ułamek ekranu (0..1), np. (0.25, 0.3) = niebo z lewej u góry
@export var duration := 6.0  ## sekundy
@export var zoom_from := 1.0  ## 1.0 = obraz dokładnie wypełnia ekran
@export var zoom_to := 1.12
@export var pan := Vector2.ZERO  ## kierunek przesuwania (-1..1 w obu osiach), np. (0, -1) = w górę


## Ustawienie obrazu na ekranie w chwili `progress` (0..1): skala i środek obrazu w pikselach ekranu.
## Obraz zawsze wypełnia cały ekran: przesunięcie nie wychodzi poza zapas z przybliżenia.
func framing(progress: float, view_size: Vector2) -> Dictionary:
	var tex_size := Vector2(texture.get_size()) if texture else view_size
	var cover := maxf(view_size.x / tex_size.x, view_size.y / tex_size.y)
	var t := smoothstep(0.0, 1.0, clampf(progress, 0.0, 1.0))
	var scale := cover * maxf(lerpf(zoom_from, zoom_to, t), 1.0)
	var margin := (tex_size * scale - view_size) / 2.0
	var direction := pan.clamp(-Vector2.ONE, Vector2.ONE)
	var offset := -direction * margin * (t * 2.0 - 1.0)  # kamera jedzie w stronę `pan`, obraz w przeciwną
	return {"scale": scale, "position": view_size / 2.0 + offset}


## Środek dużego napisu w pikselach ekranu (zawsze na ekranie).
func title_center(view_size: Vector2) -> Vector2:
	return title_anchor.clamp(Vector2.ZERO, Vector2.ONE) * view_size


## Widoczność tytułu w chwili `progress` (0..1): tytuł wchodzi chwilę po obrazie, jak w czołówce anime.
func title_alpha(progress: float) -> float:
	return smoothstep(TITLE_FADE_FROM, TITLE_FADE_TO, progress)
