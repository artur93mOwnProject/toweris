class_name DialogueChoice
extends Resource
## Jedna odpowiedź do wyboru na końcu rozmowy: ustawia flagę fabularną i może mieć dalszy ciąg (`reply`).

@export var text := ""  ## klucz tłumaczenia
@export var flag := ""  ## ustawiana po wybraniu; pusta = nic
@export var reply: Dialogue  ## kwestie po wybraniu; puste = koniec rozmowy
