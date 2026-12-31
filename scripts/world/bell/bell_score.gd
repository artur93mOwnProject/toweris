class_name BellScore
extends RefCounted
## Punkty za uderzenie w dzwon: próg zaliczenia, siła dźwięku i to, co licznik pokazuje w danej chwili.

const PASS := 100
const FULL := 200  ## tyle mieści pasek; mocniejsze uderzenie wypełnia go całego
const COUNT_TIME := 1.1  ## sekundy, przez które licznik rośnie
const POWERS: Array[int] = [1, PASS, 150, 500]  ## od tylu punktów kolejny stopień siły


static func passed(score: int) -> bool:
	return score >= PASS


## Siła uderzenia od 0 (cisza) do 4: ile razy dzwon się wychyli, ile fal pójdzie i jak zadrży ekran.
static func power(score: int) -> int:
	return POWERS.filter(func(from: int) -> bool: return score >= from).size()


## Liczba na liczniku po `time` sekundach: najpierw rośnie szybko, przy końcu zwalnia.
static func shown(score: int, time: float) -> int:
	var part := clampf(time / COUNT_TIME, 0.0, 1.0)
	return floori(score * (1.0 - pow(1.0 - part, 3.0)))


static func bar_part(points: int) -> float:
	return clampf(float(points) / FULL, 0.0, 1.0)
