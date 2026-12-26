class_name PortraitBook
extends Resource
## Spis portretów: klucz imienia mówcy -> grafika 64×64, a jego miny pod kluczem z dopiskiem, np. NAME_HERO/joy. Dzięki niemu dialogi nie powtarzają portretu
## w każdej kwestii; portret wpisany w samej kwestii ma pierwszeństwo.

@export var portraits: Dictionary[String, Texture2D] = {}


## Portret do pokazania przy tej kwestii albo null (narrator i postacie bez portretu).
## Mówca bez tej miny pokazuje zwykłą twarz.
func portrait_for(line: DialogueLine) -> Texture2D:
	if line.portrait != null:
		return line.portrait
	return portraits.get("%s/%s" % [line.speaker, line.mood], portraits.get(line.speaker))
