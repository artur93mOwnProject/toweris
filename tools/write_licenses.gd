extends SceneTree
## Zapisuje licencje, które trzeba dołączyć do gry: Godot, biblioteki w nim użyte, czcionka i grafika.
##
## Uruchomienie: godot --headless --path . --script res://tools/write_licenses.gd -- plik.txt

const OWN := """TOWERIS DEMO: THIRD-PARTY NOTICES

Font: m6x11plus by Daniel Linssen (https://managore.itch.io/m6x11)
Graphics: some tiles and sprites from the Ninja Adventure Asset Pack by Pixel-boy and AAA (CC0)

This game uses Godot Engine, available under the following license:

"""


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("Podaj plik wynikowy")
		quit(1)
		return
	var text := OWN + Engine.get_license_text() + "\n\nTHIRD-PARTY COMPONENTS OF GODOT ENGINE\n"
	for component: Dictionary in Engine.get_copyright_info():
		text += "\n%s\n" % component["name"]
		for part: Dictionary in component["parts"]:
			text += "  (c) %s\n  License: %s\n" % ["\n  (c) ".join(part["copyright"]), part["license"]]
	var licenses := Engine.get_license_info()
	for title: String in licenses:
		text += "\n\n%s\n\n%s\n" % [title, licenses[title]]
	var file := FileAccess.open(args[0], FileAccess.WRITE)
	if file == null:
		push_error("Nie można zapisać %s" % args[0])
		quit(1)
		return
	file.store_string(text)
	quit()
