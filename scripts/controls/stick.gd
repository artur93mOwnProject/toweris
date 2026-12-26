class_name Stick
extends RefCounted
## Zamienia wychylenie gałki na jeden z czterech kierunków. Gałka wysyła dziesiątki zdarzeń na jedno wychylenie,
## więc bez tego menu przeskakiwałoby kilka pozycji naraz. Puszcza później, niż łapie, żeby kierunek nie drgał.

const CATCH := 0.55
const RELEASE := 0.35
const SWITCH := 1.3  ## o tyle razy druga oś musi być mocniejsza, żeby zmienić kierunek w trakcie

var direction := Vector2i.ZERO


## Nowe wychylenie; zwraca, czy kierunek się zmienił.
func update(tilt: Vector2) -> bool:
	var next := _direction_of(tilt)
	if next == direction:
		return false
	direction = next
	return true


func _direction_of(tilt: Vector2) -> Vector2i:
	var held := Vector2(direction).dot(tilt)  # jak mocno gałka dalej stoi w obecnym kierunku
	var strongest := maxf(absf(tilt.x), absf(tilt.y))
	if direction != Vector2i.ZERO and held >= RELEASE and strongest < held * SWITCH:
		return direction
	if strongest < CATCH:
		return Vector2i.ZERO
	return Vector2i(int(signf(tilt.x)), 0) if absf(tilt.x) >= absf(tilt.y) else Vector2i(0, int(signf(tilt.y)))
