class_name WorldClouds
extends RefCounted
## Chmury nad nieodkrytymi krainami: ławica namalowana raz (tools/art/worldpaint/minimap.py), wycięta tam, gdzie
## kraina jest odkryta. Brzeg idzie po kłębach (przezroczystość ławicy = ich wypukłość) i rzuca cień na ziemię.

const BANK := preload("res://assets/world/world_clouds.png")  ## zakładka Mapa
const MINI_BANK := preload("res://assets/world/world_clouds_mini.png")  ## minimapa
const BLUR := 4  ## tyle razy mniejsza maska robi miękkie przejście, z którego kłęby wycinają brzeg
const EDGE := 0.5
const PUFF := 0.75  ## jak mocno kłęby wystają poza brzeg krainy
const SHADOW := Color(0.07, 0.14, 0.28, 0.4)
const SHADOW_DROP := Vector2i(1, 2)
const RIM := Color("8fb0d6")  ## spód ostatniego kłębu


## Obraz wielkości `bank`: chmury tam, gdzie `open` (maska kratek, 1 = odkryte) jest puste, reszta przezroczysta.
static func cover(open: Image, bank: Image) -> Image:
	var size := bank.get_size()
	var soft: Image = open.duplicate()
	soft.resize(maxi(1, open.get_width() / BLUR), maxi(1, open.get_height() / BLUR), Image.INTERPOLATE_BILINEAR)
	soft.resize(size.x, size.y, Image.INTERPOLATE_CUBIC)
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var clouded := PackedByteArray()
	clouded.resize(size.x * size.y)
	for y in size.y:
		for x in size.x:
			var puff := bank.get_pixel(x, y)
			var bulge := puff.a * 2.0 - 1.0
			if soft.get_pixel(x, y).r < EDGE + (bulge - EDGE) * PUFF:
				clouded[y * size.x + x] = 1
				image.set_pixel(x, y, Color(puff, 1.0))
	for y in size.y:
		for x in size.x:
			if clouded[y * size.x + x]:
				if y + 1 < size.y and not clouded[(y + 1) * size.x + x]:
					image.set_pixel(x, y, RIM)
			elif x >= SHADOW_DROP.x and y >= SHADOW_DROP.y and clouded[(y - SHADOW_DROP.y) * size.x + x - SHADOW_DROP.x]:
				image.set_pixel(x, y, SHADOW)
	return image
