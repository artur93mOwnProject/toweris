class_name CavePainting
extends RefCounted
## Wnętrze korzenia (sztolnia, przejście do Kohaku): kafelki trzymają kolizje, a widać obraz z tools/art/paint_caves.py.
## Kolejność: generator mapy (zapisuje układ), paint_caves.py, --import i jeszcze raz generator.

const LAYOUT := "res://art/pixellab/world/places/%s_layout.json"
const PAINTING := "res://assets/world/%s_terrain.png"
const FLOOD := "res://assets/world/%s_flood.png"  ## maska wody przelewanej zastawkami
const BED := "res://assets/world/%s_bed.png"  ## mokre dno pod nią
const WATER_MATERIAL := "res://data/materials/cave_water.tres"  ## w korzeniu nie ma słońca, więc woda jest ciemniejsza
const WATER_PICTURE := "res://art/pixellab/world/places/%s_water.png"


## `water_mask`: gdzie zapisać maskę żywej wody (pusta = mapa bez wody).
static func dress(map: HollowMapBuilder, map_name: String, water_mask := "") -> void:
	_save_layout(map, map_name)
	var path := PAINTING % map_name
	if not ResourceLoader.exists(path):
		push_warning("Brak %s: uruchom tools/art/paint_caves.py, --import i generator jeszcze raz" % path)
		return
	var painting := Sprite2D.new()
	painting.name = "PlacePainting"
	painting.texture = load(path)
	painting.centered = false
	if not water_mask.is_empty():
		var picture := Image.load_from_file(ProjectSettings.globalize_path(WATER_PICTURE % map_name))
		picture.convert(Image.FORMAT_L8)
		map.place_living_water(WaterMask.bake(picture.get_data(), picture.get_size()), water_mask)
		map.root.get_node("LivingWater").set("material", load(WATER_MATERIAL))
	for zone in map.root.get_children():
		if "flooded_when_set" in zone:  # FloodZone; sam typ wymagałby autoloadów gry, których generator nie ma
			zone.set("mask", load(FLOOD % map_name))
			zone.set("bed", load(BED % map_name))
	map.root.add_child(painting)
	map.root.move_child(painting, map.obstacles.get_index() + 1)
	painting.owner = map.root


static func _save_layout(map: HollowMapBuilder, map_name: String) -> void:
	var file := FileAccess.open(LAYOUT % map_name, FileAccess.WRITE)
	file.store_string(JSON.stringify({"rows": map.cell_rows(), "trail": map.trail_vertices(),
			"floods": map.floods.map(func(r: Rect2i) -> Array: return [r.position.x, r.position.y, r.size.x, r.size.y])}))
