class_name DevStart
extends Resource
## Start gry od środka fabuły, tylko w wersji deweloperskiej: `godot --path . -- --boss` wczytuje
## data/dev_starts/boss.tres i zaczyna od razu na mapie, z flagami fabularnymi, przedmiotami i PD,
## jakie bohater miałby w tym miejscu gry. Z niepustym `monsters` (`-- --fight`) od razu zaczyna walkę.
## Gracz tego nie zobaczy (gotowa gra to nie wersja debug).

const DIR := "res://data/dev_starts/"
const ARG_PREFIX := "--"
const LEVEL_ARG := "--level="  ## `-- --maze1 --level=20`: poziom drużyny do szybkiego sprawdzania

@export_file("*.tscn") var map := ""
@export var spawn := Vector2i.ZERO  ## kratka bohatera na mapie
@export var facing := Vector2i.DOWN
@export var flags: Array[String] = []  ## co już się wydarzyło (np. zebrane drewno)
@export var items: Array[Item] = []  ## do plecaka
@export var equip: Array[Item] = []  ## do plecaka i od razu na bohatera
@export var xp := 0  ## PD każdego w drużynie (10 = 2. poziom)
@export var gold := 0  ## złoto w portfelu
@export var skills: Array[Skill] = []  ## poznane umiejętności bohatera
@export var monsters: Array[PackedScene] = []  ## walka od razu po wejściu na mapę (sceny z scenes/monsters/)


## Start z argumentów gry (po `--`): pierwszy `--nazwa`, dla którego jest data/dev_starts/<nazwa>.tres.
## Inne argumenty (np. narzędzi: `--collisions`) są pomijane; brak pasującego = null.
static func from_args(args: PackedStringArray) -> DevStart:
	for path in paths_for(args):
		if ResourceLoader.exists(path):
			return load(path) as DevStart
	return null


## Poziom drużyny z argumentu `--level=N`; 0 = bez zmiany (poziom wynika z PD startu).
static func level_from_args(args: PackedStringArray) -> int:
	for arg in args:
		if arg.begins_with(LEVEL_ARG):
			return maxi(arg.trim_prefix(LEVEL_ARG).to_int(), 0)
	return 0


## Ścieżki zasobów, o które mogą prosić argumenty (bez sprawdzania, czy istnieją).
static func paths_for(args: PackedStringArray) -> Array[String]:
	var result: Array[String] = []
	for arg in args:
		var name := arg.trim_prefix(ARG_PREFIX)
		if arg.begins_with(ARG_PREFIX) and name.is_valid_filename() and not name.contains("="):
			result.append(DIR + name + ".tres")
	return result


## Stan świata przed wejściem na mapę (mapa przy starcie sprawdza flagi): flagi i plecak.
## `set_flag`: funkcja (flag: String) -> void.
func apply_story(set_flag: Callable, inventory: Inventory) -> void:
	for flag in flags:
		set_flag.call(flag)
	for item in items + equip:
		inventory.add(item)


## Drużyna po wejściu na mapę (tworzy ją mapa): PD dla wszystkich, broń z plecaka i umiejętności dla bohatera.
func apply_party(party: Array[Battler], inventory: Inventory, level := 0) -> void:
	if party.is_empty():
		return
	var hero := party[0]
	for item in equip:
		hero.equipment.equip(item, inventory)
	for member in party:
		var wanted := maxi(xp, Battler.xp_for_level(level) - member.xp if level > 0 else 0)
		if wanted > 0:
			member.gain_xp(wanted)
	for skill in skills:
		hero.learn(skill)
