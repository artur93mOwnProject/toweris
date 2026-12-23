class_name RandomEncounters
extends Node
## Losowe walki na mapie (mapa świata): dziecko mapy z tabelą spotkań. FloorMap pyta po każdym kroku
## bohatera; wyłącznik w menu (System) to `enabled`, czytany przez `is_enabled`.

const GROUP := "random_encounters"  ## po tej grupie poznajemy mapę świata

@export var table: EncounterTable

## Czy losowe walki są włączone; w grze Game.random_battles, w testach podmiana.
var is_enabled: Callable = func() -> bool: return Game.random_battles

var _rules: EncounterRules
var _rng := RandomNumberGenerator.new()
var _forced := false


func _ready() -> void:
	add_to_group(GROUP)
	_rng.randomize()
	reset()


## Licznik bezpiecznych kroków od nowa (po wejściu na mapę i po każdej walce).
func reset() -> void:
	_rules = EncounterRules.new(table.safe_steps, table.chance)


## Następny krok na pewno zacznie walkę, o ile są włączone (test w grze).
func force_next() -> void:
	_forced = true


## Krok bohatera: grupa potworów do walki albo pusta lista.
func step() -> Array[PackedScene]:
	if not is_enabled.call() or not (_rules.step(_rng.randf()) or _forced):
		return []
	_forced = false
	_rules.reset()
	return table.pick_group(_rng)
