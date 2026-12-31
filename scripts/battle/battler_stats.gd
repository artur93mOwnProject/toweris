class_name BattlerStats
extends Resource
## Statystyki uczestnika walki (bohater albo potwór). Pliki w data/battlers/.

const MENU_ANIMATION := &"idle_south"  ## animacja z menu_frames pokazywana w zakładce Ekwipunek

@export var display_name := ""  # klucz tłumaczenia, np. NAME_SLIME (locale/translations.csv)
@export var is_boss := false  ## walka ma muzykę bossa
@export var max_hp := 10
@export var attack := 0  ## Atak: siła ciosu, dodawana do obu końców zakresu obrażeń
@export var damage_min := 1  ## zakres obrażeń ciosu bez Ataku (Obrażenia = ten zakres + Atak)
@export var damage_max := 2
@export var max_sp := 0  ## punkty umiejętności (bohaterowie)
@export var defense := 0  ## Obrona: zmniejsza obrażenia ciosów bez żywiołu (DamageRules)
@export var magic_defense := 0  ## Obrona magiczna: zmniejsza obrażenia umiejętności z żywiołem
@export var power := 0  ## Moc: siła umiejętności bloomu (+5% obrażeń umiejętności za punkt)
@export var speed := 0  ## Szybkość: kto szybszy, ten wcześniej rusza się w rundzie (TurnOrder)
@export var luck := 0  ## Szczęście: szansa na cios krytyczny (%) i unik (połowa tego)
@export var battle_texture: Texture2D  # bohaterowie patrzą w lewo (west), potwory w prawo/przód
## Potwory: klatki animacji (data/sprites/, animacja `idle`); gdy są, walka gra je zamiast battle_texture.
@export var battle_frames: SpriteFrames
@export var look: SkillLook  ## potwór: wygląd zwykłego ciosu; null = doskok i cios
@export var turn_icon: Texture2D  ## miniatura w kolejce tur; null = czubek grafiki (BattleActor.head)
## Bohaterowie: klatki postaci w zakładce Ekwipunek (animacja MENU_ANIMATION, przodem do gracza).
@export var menu_frames: SpriteFrames
@export var breathing := 0.0  ## o ile potwór rozpłaszcza się przy oddechu (0 = bez oddechu), na mapie i w walce

## Bohaterowie: jaką bronią umieją walczyć; pusta = każdą. Klatki broni (Item.battle_frames) są rysowane dla jednej postaci.
@export var weapon_kinds: Array[Item.WeaponKind] = []
@export var shows_gear := true  ## bohaterowie: założone rzeczy widać na postaci w zakładce Ekwipunek (warstwy pasują do jej sylwetki)
@export var bloom_color := Color("ffaa50")  ## bohaterowie: środek kwiatu w zakładce Kwiat; bohater: „chyba ogień” (słońce ujawni się później)
## Bohaterowie poza pierwszym: postać na mapie na czas walki (SceneActor), bo na mapie widać tylko pierwszego.
@export var fighter: PackedScene

## Bohaterowie: cios Crux, gdy pasek Crux jest pełny (null = postać nie ma ciosu Crux).
@export var crux_skill: Skill

## Bohaterowie: umiejętności, z którymi się rodzą (Battler.newcomer), np. pierwszy cios w żywiole bloomu.
@export var innate_skills: Array[Skill] = []
## Bohaterowie: żywioły bloomu; umiejętności innych żywiołów postać się nie nauczy (ogólnych tak).
@export var bloom_elements: Array[Element.Kind] = []

@export_group("Rozwój")
@export var xp_reward := 0  # potwory: ile PD daje za pokonanie
@export var lesson_xp := 0  # boss: tyle PD uczy przegrana walka z nim (BossLesson); 0 = nic
@export var lesson_below := 0  # boss: przegrana uczy tylko bohatera poniżej tego poziomu
@export var gold_reward := 0  # potwory: ile złota daje za pokonanie
@export var hp_per_level := 0  # bohaterowie: przyrost max HP na poziom
@export var attack_per_level := 0  # bohaterowie: przyrost Ataku na poziom
@export var sp_per_level := 0  # bohaterowie: przyrost max SP na poziom
## Przyrosty ułamkowe (0.5 = +1 co dwa poziomy); każda postać ma własny profil rozwoju.
@export var defense_per_level := 0.0
@export var magic_defense_per_level := 0.0
@export var power_per_level := 0.0
@export var speed_per_level := 0.0
@export var luck_per_level := 0.0

@export_group("Zamiary")
@export var heavy: EnemyMove  ## potwory: mocny cios z zapowiedzią (null = tylko zwykłe ataki)
@export var other_heavies: Array[EnemyMove] = []  ## kolejne mocne ciosy: za każdym razem szykuje losowy z nich i z `heavy`
@export var soft_when_broken := false  ## twarda skóra: przełamany traci Obronę i Obronę magiczną (dzik)

@export var rage: BossRage  ## bossowie: druga część walki, gdy ranny wpada w szał (null = bez niej)

@export_group("Żywioły")
@export var weak_to: Array[Element.Kind] = []  ## te żywioły ranią mocniej (Element.MULTIPLIER)
@export var resists: Array[Element.Kind] = []  ## te żywioły ranią słabiej

@export_group("Pancerz")
@export var guard_regrow_turns := 0  # 0 = bez pancerza; inaczej po ilu rundach rozbity pancerz odrasta
## Lekcja: gdy zwykły atak bohatera odbije się od pancerza, a bohater nie zna ciosu rozbijającego
## pancerz, leci ten dialog i bohater uczy się tej umiejętności (King Slime uczy cięcia).
@export var guard_lesson: Skill
@export var guard_lesson_dialogue: Dialogue
@export var guard_break_dialogue: Dialogue  ## ta sama lekcja, gdy pancerz pękł od przełamania
