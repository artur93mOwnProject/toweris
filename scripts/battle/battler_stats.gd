class_name BattlerStats
extends Resource
## Statystyki uczestnika walki (bohater albo potwór). Pliki w data/battlers/.

@export var display_name := ""  # klucz tłumaczenia, np. NAME_SLIME (locale/translations.csv)
@export var max_hp := 10
@export var attack_min := 1
@export var attack_max := 2
@export var max_sp := 0  ## punkty umiejętności (bohaterowie)
@export var battle_texture: Texture2D  # bohaterowie patrzą w lewo (west), potwory w prawo/przód
## Potwory: klatki animacji (data/sprites/, animacja `idle`); gdy są, walka gra je zamiast battle_texture.
@export var battle_frames: SpriteFrames
@export var breathing := 0.0  ## o ile potwór rozpłaszcza się przy oddechu (0 = bez oddechu), na mapie i w walce

## Bohaterowie: kwiat umiejętności (miejsca na umiejętności po płatkach i etapach), null = brak.
@export var skill_tree: SkillTree
## Bohaterowie: cios Crux, gdy pasek Crux jest pełny (null = postać nie ma ciosu Crux).
@export var crux_skill: Skill

@export_group("Rozwój")
@export var xp_reward := 0  # potwory: ile PD daje za pokonanie
@export var hp_per_level := 0  # bohaterowie: przyrost max HP na poziom
@export var attack_per_level := 0  # bohaterowie: przyrost ataku (min i max) na poziom
@export var sp_per_level := 0  # bohaterowie: przyrost max SP na poziom

@export_group("Żywioły")
@export var weak_to: Array[Element.Kind] = []  ## te żywioły ranią mocniej (Element.MULTIPLIER)
@export var resists: Array[Element.Kind] = []  ## te żywioły ranią słabiej

@export_group("Pancerz")
@export var guard_regrow_turns := 0  # 0 = bez pancerza; inaczej po ilu rundach rozbity pancerz odrasta
## Lekcja: gdy zwykły atak bohatera odbije się od pancerza, a bohater nie zna ciosu rozbijającego
## pancerz, leci ten dialog i bohater uczy się tej umiejętności (King Slime uczy cięcia).
@export var guard_lesson: Skill
@export var guard_lesson_dialogue: Dialogue
