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
##   3. rozdział Kohaku: walki na drodze, nocleg, walki w sztolni i Stary Odyniec (jaki poziom ma wtedy gracz i czy wygra),
##   4. Starego Odyńca dla graczy, którzy przegapiają część zapowiedzi,
##   5. dwie próby kandydatów na poziomach, z którymi gracz kończy demo: uważny gracz, roztargniony i style, które mają przegrać,
##   6. bohatera z Asebim: samo bicie i osłabianie wrogów (DuoSim),
##   7. labirynt: strażnika i nowe potwory dla drużyny na poziomach 6–8 (TeamSim),
##   8. sam Cleave i sam Ember Slash (spam); przed królem bohater zna tylko Ember Slash.

const TABLE_PATH := "res://data/encounters/region_1.tres"  ## wczytywana po starcie: sceny potworów używają autoloadu Game
const SLIME := preload("res://data/battlers/slime.tres")
const MUSHROOM := preload("res://data/battlers/mushroom.tres")
const BOAR := preload("res://data/battlers/boar.tres")
const KING := preload("res://data/battlers/king_slime.tres")
const OLD_BOAR := preload("res://data/battlers/old_boar.tres")
const BAT := preload("res://data/battlers/bat.tres")
const BEETLE := preload("res://data/battlers/beetle.tres")
const STUMP := preload("res://data/battlers/stump.tres")
const WOLF := preload("res://data/battlers/wolf.tres")
## Grupy z kolejnych poziomów sztolni, takie jak w tools/maps/build_hollow.gd, build_hollow_2.gd i build_hollow_3.gd.
const CAVES: Array[Array] = [
	[[BAT], [STUMP], [STUMP, BAT], [BAT, BAT], [BEETLE], [BEETLE, BAT], [WOLF, WOLF]],
	[[BAT, BAT], [BEETLE, BAT], [BEETLE, BEETLE], [STUMP, BAT], [BAT, BAT, BAT], [WOLF, WOLF], [WOLF, STUMP]],
	[[WOLF, BEETLE], [BAT, BAT, BAT], [STUMP, WOLF], [BEETLE, BEETLE]],
]
const CAVE_LEVELS := [[3, 4], [4, 5, 6], [5, 6, 7]]  ## poziomy bohatera, z którymi gracz tam bywa
const ROAD_FIGHTS := 2  ## tyle losowych walk wypada zwykle między Erabarą a Kohaku
const GROUPS: Array[Array] = [[SLIME], [MUSHROOM], [BOAR], [SLIME, SLIME], [SLIME, MUSHROOM], [SLIME, BOAR],
	[BOAR, MUSHROOM], [KING]]
const STYLES := {
	BattleSim.Style.ATTACK: "atak",
	BattleSim.Style.SPAM: "cleave",
	BattleSim.Style.READ: "czyta",
	BattleSim.Style.READ_SKILL: "czyta+cl",
}
const CARES: Array[float] = [0.4, 0.6, 0.8, 1.0]  ## gracz roztargniony … gracz, który się nie myli
const TRIALS := [preload("res://data/battlers/candidate_hammer.tres"), preload("res://data/battlers/candidate_archer.tres")]
const TRIAL_LEVELS: Array[int] = [5, 6, 7, 8]
const TRIAL_PLAYERS := {  ## kto próbuje: [styl, jaką część zapowiedzi zauważa]
	"uważny": [BattleSim.Style.SAVE_SKILL, 1.0],
	"zauważa 80%": [BattleSim.Style.SAVE_SKILL, 0.8],
	"zauważa 60%": [BattleSim.Style.SAVE_SKILL, 0.6],
	"atak": [BattleSim.Style.ATTACK, 1.0],
	"cleave": [BattleSim.Style.SPAM, 1.0],
	"tylko obrona": [BattleSim.Style.ALWAYS_BRACE, 1.0],
	"tylko mocne": [BattleSim.Style.ALWAYS_STRONG, 1.0],
	"tylko sidła": [BattleSim.Style.ALWAYS_SNARE, 1.0],
}
const DUO_LEVEL := 6
const DUO_GROUPS: Array[Array] = [[WOLF, WOLF], [STUMP, WOLF], [BEETLE, BEETLE], [BOAR, BOAR, BOAR], [WOLF, WOLF, BEETLE]]
const GUARDIAN := preload("res://data/battlers/root_guardian.tres")
const MOTH := preload("res://data/battlers/glow_moth.tres")
const ROOTLING := preload("res://data/battlers/rootling.tres")
const MAZE_LEVELS: Array[int] = [5, 6, 7]
const MAZE_GROUPS: Array[Array] = [[GUARDIAN], [MOTH], [ROOTLING], [MOTH, ROOTLING], [ROOTLING, STUMP], [MOTH, MOTH], [MOTH, MOTH, ROOTLING], [MOTH, BAT], [BEETLE], [BEETLE, BAT], [STUMP]]
const MAZE_PLAYERS := {  ## kto gra: [styl, jaką część zapowiedzi zauważa, ile ma mikstur, czy zna wspólną technikę]
	"atak": [TeamSim.Style.MASH, 1.0, 0, false],
	"umiejętności": [TeamSim.Style.SKILLS, 1.0, 0, false],
	"tylko obrona": [TeamSim.Style.BRACE, 1.0, 0, false],
	"zauważa 60%": [TeamSim.Style.SMART, 0.6, 0, false],
	"zauważa 80%": [TeamSim.Style.SMART, 0.8, 0, false],
	"80% + 2 mikstury": [TeamSim.Style.SMART, 0.8, 2, false],
	"uważny": [TeamSim.Style.SMART, 1.0, 0, false],
	"uważny + technika": [TeamSim.Style.SMART, 1.0, 0, true],
}
const SHOP_GEAR: Array[Item] = [preload("res://data/items/wooden_shield.tres"), preload("res://data/items/leather_cap.tres"),
	preload("res://data/items/leather_jerkin.tres"), preload("res://data/items/leather_boots.tres")]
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
	_chapter()
	_hollow()
	_boss()
	_trials()
	_duo()
	_maze()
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


## Rozdział Kohaku od początku; `n` walk na każdym poziomie sztolni przed odyńcem (reszta ominięta).
func _chapter() -> void:
	print("\nROZDZIAŁ KOHAKU (%d prób): %% dojścia do odyńca / śr. poziom przy nim / %% wygranych z nim / śr. poziom na końcu dema" % _fights)
	var counts := [2, 4, 7]
	print(_row("walki na poziom:", counts.map(func(n: int) -> String: return str(n))))
	for style: BattleSim.Style in STYLES:
		var cells: Array[String] = []
		for count: int in counts:
			_sim.rng.seed = SEED
			var arrived := 0
			var levels := 0
			var wins := 0
			var last_levels := 0
			for i in _fights:
				var hero := _hero_after_prologue()
				if not _survives(hero, style, count):
					continue
				arrived += 1
				levels += hero.level
				if _sim.fight(hero, [OLD_BOAR], style).won:
					wins += 1
					last_levels += hero.level
			cells.append("%s %.1f %s %.1f" % [_percent(arrived, _fights), float(levels) / maxi(arrived, 1), _percent(wins, arrived),
					float(last_levels) / maxi(wins, 1)])
		print(_row(STYLES[style], cells))


## Każda grupa ze sztolni od pełnego zdrowia, na poziomach, które gracz tam ma.
func _hollow() -> void:
	for i in CAVES.size():
		for level: int in CAVE_LEVELS[i]:
			print("\nSZTOLNIA %d, POZIOM BOHATERA %d (HP %d): %% wygranych / stracone HP / rundy" % [
					i + 1, level, BattleSim.hero_at(level).max_hp()])
			print(_row("", STYLES.values()))
			for group: Array in CAVES[i]:
				var cells: Array[String] = []
				for style: BattleSim.Style in STYLES:
					cells.append(_measure(group, style, level))
				print(_row(_names(group), cells))


## Stary Odyniec dla graczy, którzy część zapowiedzi szarży przegapiają, także rannych na starcie.
func _boss() -> void:
	print("\nSTARY ODYNIEC (%d walk): %% wygranych na poziomach %s" % [_fights, CAVE_LEVELS[-1]])
	print(_row("zauważa zapowiedzi:", CARES.map(func(care: float) -> String: return "%d%%" % roundi(care * 100.0))))
	for health: float in [1.0, 0.7]:
		for style: BattleSim.Style in [BattleSim.Style.READ, BattleSim.Style.READ_SKILL]:
			var cells: Array[String] = []
			for care: float in CARES:
				_sim.care = care
				cells.append(" ".join(CAVE_LEVELS[-1].map(func(level: int) -> String: return _boss_wins(style, level, health))))
			print(_row("%s, HP %d%%" % [STYLES[style], roundi(health * 100.0)], cells))
	_sim.care = 1.0


## Próby kandydatów: sam bohater, bez przedmiotów, od pełnego zdrowia.
func _trials() -> void:
	for stats: BattlerStats in TRIALS:
		print("\nPRÓBA %s (%d walk): %% wygranych" % [_names([stats]), _fights])
		print(_row("", TRIAL_PLAYERS.keys()))
		for level in TRIAL_LEVELS:
			for dressed: bool in [false, true]:
				_sim.gear.assign(SHOP_GEAR if dressed else [])
				var cells: Array[String] = []
				for player: Array in TRIAL_PLAYERS.values():
					_sim.rng.seed = SEED
					_sim.care = player[1]
					cells.append(_percent(roundi(_sim.win_rate([stats], player[0], level, _fights) * _fights), _fights))
				print(_row("poz. %d%s" % [level, " + sklep" if dressed else ""], cells))
	_sim.care = 1.0
	_sim.gear.clear()


## Bohater z Asebim; próby kandydatów stoją tu za silnego przeciwnika, w grze bohater walczy w nich sam.
func _maze() -> void:
	print("\n== Labirynt (wygrane %, stracone HP obu, rundy) ==")
	for group in MAZE_GROUPS:
		print(" + ".join(group.map(func(stats: BattlerStats) -> String: return stats.resource_path.get_file().get_basename())))
		for player: String in MAZE_PLAYERS:
			var line := "  %-18s" % player
			for level in MAZE_LEVELS:
				var sim := TeamSim.new()
				sim.rng.seed = SEED
				sim.care = MAZE_PLAYERS[player][1]
				sim.potions = MAZE_PLAYERS[player][2]
				sim.knows_duo = MAZE_PLAYERS[player][3]
				var result := sim.average(group, MAZE_PLAYERS[player][0], level, mini(_fights, 400))
				line += "  poz. %d: %3.0f%% -%3.0f HP %4.1f r." % [level, result.won * 100.0, result.lost, result.rounds]
			print(line)


func _duo() -> void:
	print("\nBOHATER I ASEBI, poziom %d (%d walk): %% wygranych / stracone HP / rundy" % [DUO_LEVEL, _fights])
	print(_row("", ["samo bicie", "znak", "drętwe igły", "znak + igły"]))
	for group: Array in DUO_GROUPS + [[TRIALS[0]], [TRIALS[1]]]:
		var cells: Array[String] = []
		for style: DuoSim.Style in DuoSim.Style.values():
			var duo := DuoSim.new()
			duo.rng.seed = SEED
			var result := duo.average(group, style, DUO_LEVEL, _fights)
			cells.append("%3d%% %4.1f %4.1f" % [roundi(result.won * 100.0), result.lost, result.rounds])
		print(_row(_names(group), cells))


func _boss_wins(style: BattleSim.Style, level: int, health: float) -> String:
	_sim.rng.seed = SEED
	var wins := 0
	for i in _fights:
		var hero := BattleSim.hero_at(level)
		hero.hp = roundi(hero.max_hp() * health)
		wins += int(_sim.fight(hero, [OLD_BOAR], style).won)
	return _percent(wins, _fights)


## Po trzech strażnikach i królu, wyspany w domu, z cięciem.
func _hero_after_prologue() -> Battler:
	var hero := BattleSim.hero_at(1)
	hero.gain_xp(GUARDS * SLIME.xp_reward + KING.xp_reward)
	hero.heal_full()
	return hero


## Droga do Kohaku, nocleg i `count` walk na każdym poziomie sztolni (na niższych poziomach są ogniska).
func _survives(hero: Battler, style: BattleSim.Style, count: int) -> bool:
	for i in ROAD_FIGHTS:
		if not _sim.fight(hero, _random_group(), style).won:
			return false
	hero.heal_full()
	for cave: Array in CAVES:
		for group: Array in cave.slice(0, count):
			if not _sim.fight(hero, group, style).won:
				return false
		hero.heal_full()
	return true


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
