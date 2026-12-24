extends SceneTree
## Tabela balansu walki: tysiące walk na prawdziwych regułach (BattleSim), bez okna.
##
## Uruchomienie:
##   godot --headless --path . --script res://tools/sim_battle.gd [-- liczba_walk]
##
## Wypisuje dla stylów gry (Atak, sam Cleave, czytanie zamiarów, czytanie + Cleave):
##   1. pojedyncze walki od pełnego zdrowia na poziomach 1–4: % wygranych i średnio stracone HP,
##   2. drogę bez leczenia: trzej strażnicy → King Slime → losowe walki na mapie świata
##      (tylko awans leczy, jak w grze),
##   3. sam Cleave i sam Ember Slash (spam); przed królem bohater zna tylko Ember Slash.

const TABLE_PATH := "res://data/encounters/region_1.tres"  ## wczytywana po starcie: sceny potworów używają autoloadu Game
const SLIME := preload("res://data/battlers/slime.tres")
const MUSHROOM := preload("res://data/battlers/mushroom.tres")
const BOAR := preload("res://data/battlers/boar.tres")
const KING := preload("res://data/battlers/king_slime.tres")
const GROUPS: Array[Array] = [[SLIME], [MUSHROOM], [BOAR], [SLIME, SLIME], [SLIME, MUSHROOM], [SLIME, BOAR],
	[BOAR, MUSHROOM], [KING]]
const STYLES := {
	BattleSim.Style.ATTACK: "atak",
	BattleSim.Style.SPAM: "cleave",
	BattleSim.Style.READ: "czyta",
	BattleSim.Style.READ_SKILL: "czyta+cl",
}
const LEVELS := 4
const DEFAULT_FIGHTS := 1000
const SEED := 11
const GUARDS := 3  ## strażnicy drewna w lesie
const MAX_WORLD_FIGHTS := 30

var _sim := BattleSim.new()
var _fights := DEFAULT_FIGHTS
var _table: EncounterTable
var _stats := {}  # scena potwora -> jego BattlerStats


func _initialize() -> void:
	_table = load(TABLE_PATH)
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and args[0].is_valid_int():
		_fights = maxi(int(args[0]), 1)
	_single_fights()
	_road()
	_fire()
	quit()


func _single_fights() -> void:
	for level in range(1, LEVELS + 1):
		print("\nPOZIOM %d (HP %d), %d walk: %% wygranych / stracone HP / rundy" % [
				level, BattleSim.hero_at(level).max_hp(), _fights])
		print(_row("", STYLES.values()))
		for group in GROUPS:
			var cells: Array[String] = []
			for style: BattleSim.Style in STYLES:
				cells.append(_measure(group, style, level))
			print(_row(_names(group), cells))


func _fire() -> void:
	var skills := {"cleave": BattleSim.CLEAVE, "ember": BattleSim.EMBER}
	var columns: Array[String] = []
	for level in range(1, LEVELS + 1):
		for title: String in skills:
			columns.append("poz. %d %s" % [level, title])
	print("\nCLEAVE I EMBER SLASH (spam): % wygranych / stracone HP / rundy")
	print(_row("", columns))
	for group in GROUPS:
		var cells: Array[String] = []
		for level in range(1, LEVELS + 1):
			for title: String in skills:
				_sim.main_skill = skills[title]
				cells.append(_measure(group, BattleSim.Style.SPAM, level))
		print(_row(_names(group), cells))
	_sim.main_skill = BattleSim.CLEAVE


func _measure(group: Array, style: BattleSim.Style, level: int) -> String:
	_sim.rng.seed = SEED
	var wins := 0
	var lost := 0
	var rounds := 0
	# Przed królem bohater nie zna cięcia (w grze uczy go dopiero król).
	var knows := group != [KING]
	for i in _fights:
		var result := _sim.fight(BattleSim.hero_at(level, knows), group, style)
		wins += int(result.won)
		lost += result.lost
		rounds += result.rounds
	return "%3d%% %4.1f %4.1f" % [roundi(100.0 * wins / _fights), float(lost) / _fights, float(rounds) / _fights]


func _road() -> void:
	print("\nDROGA BEZ LECZENIA (%d prób): %% prób, które przeszły dany etap" % _fights)
	print(_row("", ["strażnicy", "król", "1 walka", "3 walki", "5 walk", "śr. walk"]))
	for style: BattleSim.Style in STYLES:
		_sim.rng.seed = SEED
		var guards := 0
		var kings := 0
		var survived: Array[int] = []
		for i in _fights:
			var hero := BattleSim.hero_at(1, false)
			if not _beats_guards(hero, style):
				continue
			guards += 1
			if not _sim.fight(hero, [KING], style).won:
				continue
			kings += 1
			survived.append(_world_fights(hero, style))
		var cells: Array[String] = [_percent(guards, _fights), _percent(kings, _fights)]
		for goal: int in [1, 3, 5]:
			cells.append(_percent(survived.filter(func(n: int) -> bool: return n >= goal).size(), kings))
		var total: int = survived.reduce(func(sum: int, n: int) -> int: return sum + n, 0)
		cells.append("%.1f" % (float(total) / maxi(kings, 1)))
		print(_row(STYLES[style], cells))
	print("(kolumny z walkami: część tych, którzy pokonali króla)")


func _beats_guards(hero: Battler, style: BattleSim.Style) -> bool:
	for i in GUARDS:
		if not _sim.fight(hero, [SLIME], style).won:
			return false
	return true


## Ile losowych walk z mapy świata bohater wygrywa z rzędu.
func _world_fights(hero: Battler, style: BattleSim.Style) -> int:
	for won in MAX_WORLD_FIGHTS:
		if not _sim.fight(hero, _random_group(), style).won:
			return won
	return MAX_WORLD_FIGHTS


func _random_group() -> Array:
	return _table.pick_group(_sim.rng).map(func(scene: PackedScene) -> BattlerStats: return _stats_of(scene))


## Statystyki potwora zapisane w jego scenie (bez wstawiania jej do drzewa).
func _stats_of(scene: PackedScene) -> BattlerStats:
	if not _stats.has(scene):
		var monster := scene.instantiate()
		_stats[scene] = monster.get("stats")
		monster.free()
	return _stats[scene]


static func _names(group: Array) -> String:
	return "+".join(group.map(func(s: BattlerStats) -> String: return s.display_name.trim_prefix("NAME_").to_lower()))


static func _percent(part: int, whole: int) -> String:
	return "%d%%" % roundi(100.0 * part / maxi(whole, 1))


static func _row(title: String, cells: Array) -> String:
	var line := title.rpad(16)
	for cell: String in cells:
		line += cell.lpad(17)
	return line
