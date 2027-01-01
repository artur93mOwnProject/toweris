class_name DialogueLine
extends Resource
## Jedna kwestia dialogu. Teksty to klucze z locale/translations.csv.
## Pusty mówca = narrator (bez okienka z imieniem).

@export var speaker := ""  ## klucz imienia mówcy, np. NAME_HERO; pusty = narrator
@export_multiline var text := ""  ## klucz treści kwestii
@export_enum("calm", "joy", "surprise", "resolve") var mood := "calm"  ## mina mówcy (PortraitBook)
@export var sound := ""  ## efekt dźwiękowy na początku kwestii (assets/audio/effects/), np. uderzenie w dzwon
@export var portrait: Texture2D  ## portret mówcy 64×64 w oknie dialogu; pusty = bez portretu


func is_narration() -> bool:
	return speaker.is_empty()


## Imię mówcy w bieżącym języku.
func speaker_name() -> String:
	return "" if is_narration() else TranslationServer.translate(speaker)


## Treść kwestii w bieżącym języku, z nazwami przycisków.
func message() -> String:
	return ControlNames.fill(TranslationServer.translate(text))
