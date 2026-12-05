class_name ArrowBob
extends RefCounted
## Kołysanie strzałki wskazującej drogę (np. wejście na schody): przesuwa się o całe piksele
## w swoją stronę i wraca, żeby przyciągnąć wzrok, nie rozmywając pikseli.

const PERIOD := 1.2  ## sekundy na jedno wysunięcie i powrót
const DISTANCE := 2  ## o ile pikseli strzałka wysuwa się najdalej


## Przesunięcie strzałki skierowanej w `dir` w chwili `time` (sekundy): od 0 do DISTANCE pikseli, zawsze całe piksele.
static func offset(time: float, dir: Vector2i) -> Vector2i:
	var wave := (1.0 - cos(time / PERIOD * TAU)) / 2.0  # 0 → 1 → 0
	return dir * roundi(wave * DISTANCE)
