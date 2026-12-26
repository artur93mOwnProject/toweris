class_name BossArena
extends Resource
## Walka z bossem, w której liczą się iskry bohatera i otoczenie (dane w data/arenas/). Zwykłe walki tego nie mają.

@export var intro: Dialogue  ## zasady, raz na początku walki
@export var root_texture: Texture2D  ## korzeń między walczącymi
@export_range(0.0, 1.0) var hero_bonus := 0.15  ## o tyle mocniej bije bohater za każdą iskrę przy sobie
@export_range(0.0, 2.0) var burn_share := 0.3  ## część średniego ciosu bohatera, którą co turę parzy każda iskra na bossie
@export var root_rest := 3  ## tyle rund korzeń dymi po podcięciu bossa
@export_range(0.0, 1.0) var rage_below := 0.5  ## przy takiej części HP boss wpada w szał
@export var rage_move: EnemyMove  ## mocny cios w szale
