class_name TitleMenu
extends RefCounted
## Menu ekranu tytułowego bez sceny: pozycje, kursor i pytanie, czy nowa gra ma zastąpić zapisaną.
## „Kontynuuj” jest tylko wtedy, gdy jest co wczytać, i wtedy stoi na nim kursor.

enum Entry { CONTINUE, NEW_GAME, OPTIONS, CREDITS, QUIT }
enum Action { NONE, CONTINUE, NEW_GAME, OPTIONS, CREDITS, QUIT }

var entries: Array[Entry] = []
var cursor := MenuCursor.new()
var confirming := false  ## pytanie przed nową grą

var _has_save: bool


func _init(has_save: bool) -> void:
	_has_save = has_save
	if has_save:
		entries.append(Entry.CONTINUE)
	entries.append_array([Entry.NEW_GAME, Entry.OPTIONS, Entry.CREDITS, Entry.QUIT])
	cursor.count = entries.size()


func move(step: int) -> void:
	if not confirming:
		cursor.move(step)


## Enter: co gra ma teraz zrobić (NONE = nic, np. dopiero pojawiło się pytanie).
func accept() -> Action:
	match entries[cursor.index]:
		Entry.CONTINUE:
			return Action.CONTINUE
		Entry.OPTIONS:
			return Action.OPTIONS
		Entry.CREDITS:
			return Action.CREDITS
		Entry.QUIT:
			return Action.QUIT
	if _has_save and not confirming:
		confirming = true
		return Action.NONE
	return Action.NEW_GAME


## Esc: rezygnacja z nowej gry.
func cancel() -> void:
	confirming = false
