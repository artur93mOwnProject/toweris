class_name EnemyMove
extends Resource
## Mocny cios potwora (dane w data/moves/*.tres): potwór najpierw go zapowiada (traci turę na
## szykowanie), a w następnej turze uderza. Liczby to obrażenia przed Obroną celu.

@export var announce := ""  ## klucz tłumaczenia zapowiedzi, z %s na nazwę potwora
@export var damage_min := 1
@export var damage_max := 1
@export_range(0.0, 1.0) var chance := 0.35  ## szansa na zapowiedź w turze, w której potwór może ją zrobić
@export var hint := ""  ## klucz tłumaczenia: jak na ten cios odpowiedzieć (raz na walkę)
@export var breaks_on_brace := true  ## przyjęty w osłonie przełamuje potwora
@export var poison := 0  ## trucizna: HP co turę celu (osłona zmniejsza o połowę); 0 = bez trucizny
@export var poison_turns := 0
