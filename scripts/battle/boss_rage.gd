class_name BossRage
extends Resource
## Druga część walki z bossem: ranny wpada w szał (dane w data/bosses/). Zasady liczy RageRule.

@export_range(0.0, 1.0) var below := 0.5  ## przy takiej części HP boss wpada w szał
@export var announce := "BATTLE_RAGE"  ## klucz komunikatu, z %s na nazwę bossa
@export var gets_up_fast := true  ## przewrócony nie traci tury, tylko wstaje i bije
@export var gores := true  ## w szale zapowiedź mocnego ciosu nie zabiera tury: boss najpierw uderza
@export var stays_down := false  ## pokonany leży na ziemi do końca walki, zamiast się rozpaść (rozmowa nad nim)
## Rywal nie do pokonania: od szału szykuje ten cios i nie spada poniżej 1 HP (null = zwykły boss).
@export var finisher: EnemyMove
@export var moves: Array[EnemyMove] = []  ## od szału szykuje te ciosy zamiast dotychczasowych (puste = bez zmian)
@export var guest: BattleGuest  ## kto wtedy przychodzi z pomocą (null = nikt)
