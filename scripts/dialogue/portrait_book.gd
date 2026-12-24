class_name PortraitBook
extends Resource
## Spis portretów: klucz imienia mówcy -> grafika 64×64. Dzięki niemu dialogi nie powtarzają portretu
## w każdej kwestii; portret wpisany w samej kwestii (np. inna mina) ma pierwszeństwo.

@export var portraits: Dictionary[String, Texture2D] = {}


## Portret do pokazania przy tej kwestii albo null (narrator i postacie bez portretu).
func portrait_for(line: DialogueLine) -> Texture2D:
	return line.portrait if line.portrait != null else portraits.get(line.speaker)
