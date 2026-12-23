class_name WorldMapBuilder
extends VillageMapBuilder
## Mapa świata (miniatury jak w JRPG): teren z kafelków wioski (trawa, droga, woda), a lasy, góry i miejsca
## to małe ikony (scenes/world/objects/world/). Brzeg to ciągły pas ikon 2×2, więc jest szczelny bez krzaków.
## Bohater jest mały (MINI_FRAMES), a kroki mogą zacząć losową walkę (RandomEncounters).

const WORLD_DIR := "res://scenes/world/objects/world/"
const MINI_FRAMES := "res://data/sprites/hero_mini_frames.tres"
const ENCOUNTERS_SCRIPT := "res://scripts/encounters/random_encounters.gd"
const ICON_SIZE := 2  ## ikona lasu i gór zajmuje 2×2 kratki


## Ikona 2×2 z lewą dolną kratką w `cell`, jeśli kratki (z zapasem `margin`) są wolne.
func place_icon(scene_name: String, cell: Vector2i, margin := 0) -> bool:
	var area := Rect2i(cell + Vector2i.UP, Vector2i.ONE * ICON_SIZE).grow(margin)
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var c := Vector2i(x, y)
			if Rect2i(Vector2i.ZERO, size).has_point(c) and not is_free(c):
				return false
	add_object(WORLD_DIR + scene_name + ".tscn", cell)
	return true


## Pas ikon wokół mapy (rozmiar mapy parzysty); droga wychodząca za krawędź zostaje wolna.
func icon_border(scene_name: String) -> void:
	for x in range(0, size.x, ICON_SIZE):
		place_icon(scene_name, Vector2i(x, 1))
		place_icon(scene_name, Vector2i(x, size.y - 1))
	for y in range(3, size.y - 2, ICON_SIZE):
		place_icon(scene_name, Vector2i(0, y))
		place_icon(scene_name, Vector2i(size.x - ICON_SIZE, y))


## Kępa ikon w prostokącie (kratki), z losowymi przerwami.
func icon_cluster(scene_name: String, area: Rect2i, chance: float, margin := 0) -> void:
	for y in range(area.position.y, area.end.y, ICON_SIZE):
		for x in range(area.position.x, area.end.x, ICON_SIZE):
			if rng.randf() < chance:
				place_icon(scene_name, Vector2i(x + (y / ICON_SIZE) % 2, y + 1), margin)


func add_encounters(table_path: String) -> void:
	var node := Node.new()
	node.name = "RandomEncounters"
	node.set_script(load(ENCOUNTERS_SCRIPT))
	node.set("table", load(table_path))
	root.add_child(node)
	node.owner = root


## Mały bohater mapy świata; `offset` stawia jego stopy na kratce.
func add_mini_hero(cell: Vector2i, offset: Vector2, shadow: Vector2i) -> void:
	add_hero(cell)
	var hero: Node = root.get_node("Hero")
	hero.set("map_frames", load(MINI_FRAMES))
	hero.set("map_offset", offset)
	hero.set("map_shadow", shadow)
