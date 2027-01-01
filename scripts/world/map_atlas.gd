class_name MapAtlas
extends RefCounted
## Wczytuje i pamięta spisy map (MapInfo) po ścieżce sceny.

static var _cache := {}


static func info(scene_path: String) -> MapInfo:
	if not _cache.has(scene_path):
		var root: Node = (load(scene_path) as PackedScene).instantiate() if ResourceLoader.exists(scene_path) else Node2D.new()  # mapa jeszcze nie powstała: pusty spis
		_cache[scene_path] = MapInfo.read(root)
		root.free()
	return _cache[scene_path]
