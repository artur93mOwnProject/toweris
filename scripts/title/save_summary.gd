class_name SaveSummary
extends RefCounted
## Jedna linijka o zapisanej grze pod „Kontynuuj”: miejsce i poziom bohatera.


## Klucz nazwy mapy z jej ścieżki (scenes/world/kohaku.tscn -> MAP_KOHAKU).
static func place_key(map_path: String) -> String:
	return "MAP_" + map_path.get_file().get_basename().to_upper()


static func text(save: SaveData) -> String:
	if save == null or save.party.is_empty():
		return ""
	return TranslationServer.translate("TITLE_SAVE") % [TranslationServer.translate(place_key(save.map)), save.party[0].level]
