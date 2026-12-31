class_name StrikeResult
extends RefCounted
## Co wyszło z jednego ciosu (BattleRules.strike); Battle pokazuje to na ekranie.

var blocked := false  ## cios odbił się od pancerza: 0 obrażeń
var broke_guard := false  ## cios rozbił pancerz
var dodged := false  ## cel zrobił unik: 0 obrażeń
var critical := false  ## cios krytyczny (× DamageRules.CRIT_MULTIPLIER)
var damage := 0  ## obrażenia, które naprawdę weszły (po obronie)
var element := Element.Kind.NONE  ## żywioł ciosu
var affinity := Element.Affinity.NORMAL  ## cel słaby albo odporny na żywioł ciosu
var broke_stance := false  ## cios potwora przyjęty w osłonie przełamał go
var poisoned := false  ## cios zostawił truciznę
var interrupted := false  ## cios bohatera przerwał szykowanie i przełamał potwora
var drained := 0  ## tyle HP odzyskał atakujący (wysysanie)
var scorched := 0  ## tyle HP stracił atakujący od tarczy z ognia
var status_landed := false  ## umiejętność nałożyła też swój efekt (Skill.status)
var blinded := false  ## cios oślepił cel
var missed := false  ## atakujący nic nie widział i spudłował: 0 obrażeń
var snared := false  ## trafiony straci turę w korzeniach
