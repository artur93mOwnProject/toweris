class_name ItemLook
extends RefCounted
## Wygląd przedmiotu w menu: ikona na kolorowym kafelku jak u umiejętności, kolor wstążki na karcie i rodzaj.
## Kolor mówi, do czego rzecz służy: broń czerwona, tarcza niebieska, ubranie brązowe, przypinka fioletowa,
## do zużycia zielona, rzecz z fabuły złota.

const SIDE := 18
const STORY := Color("d9a23a")
const WEAR := Color("cfa676")  ## jasna skóra, żeby ciemne buty i czapka się odcinały
const SLOT_COLORS := {
	Item.Slot.WEAPON: Petal.COLORS[Petal.Kind.BLADE],
	Item.Slot.SHIELD: Petal.COLORS[Petal.Kind.SHIELD],
	Item.Slot.HELMET: WEAR,
	Item.Slot.ARMOR: WEAR,
	Item.Slot.BOOTS: WEAR,
	Item.Slot.BADGE: Petal.COLORS[Petal.Kind.THORN],
}

static var _tiles: Dictionary[Item, Texture2D] = {}  # raz złożone kafelki


static func tint(item: Item) -> Color:
	if item.is_equippable():
		return SLOT_COLORS[item.slot]
	return Petal.COLORS[Petal.Kind.SOURCE] if item.is_usable() else STORY


## Klucz tłumaczenia rodzaju: miejsce na ciele, do zużycia albo rzecz z fabuły.
static func kind_key(item: Item) -> String:
	if item.is_equippable():
		return "SLOT_" + Item.Slot.keys()[item.slot]
	if item.keepsake:
		return "ITEM_KIND_KEEPSAKE"
	return "ITEM_KIND_USABLE" if item.is_usable() else "ITEM_KIND_STORY"


static func tile(item: Item) -> Texture2D:
	if not _tiles.has(item):
		_tiles[item] = ImageTexture.create_from_image(_compose(tint(item), item.icon))
	return _tiles[item]


## Kafelek SIDE×SIDE ze ściętymi rogami, jaśniejszy u góry, z ikoną na środku.
static func _compose(color: Color, icon: Texture2D) -> Image:
	var image := Image.create_empty(SIDE, SIDE, false, Image.FORMAT_RGBA8)
	for y in SIDE:
		for x in SIDE:
			var corner := mini(x, SIDE - 1 - x) + mini(y, SIDE - 1 - y)
			if corner < 2:
				continue
			var edge := mini(mini(x, SIDE - 1 - x), mini(y, SIDE - 1 - y)) == 0 or corner == 2
			var inner := color.lightened(0.35) if y == 1 else color if y < SIDE / 2 else color.darkened(0.25)
			image.set_pixel(x, y, color.darkened(0.6) if edge else inner)
	if icon:
		var picture := icon.get_image()
		if picture.is_compressed():
			picture.decompress()
		picture.convert(Image.FORMAT_RGBA8)
		image.blend_rect(picture, Rect2i(Vector2i.ZERO, picture.get_size()), (Vector2i(SIDE, SIDE) - picture.get_size()) / 2)
	return image
