class_name GearLayers
extends RefCounted
## Które warstwy założonych rzeczy rysować na postaci w zakładce Ekwipunek i w jakiej kolejności
## (postać przodem). Tylko menu: na mapie i w walce bohater nie nosi broni ani zbroi.

## Kolejność rysowania od spodu: buty, zbroja, przypinka na szalu (na piersi), hełm, tarcza i broń
## w dłoniach na wierzchu.
const DRAW_ORDER: Array[Item.Slot] = [
	Item.Slot.BOOTS, Item.Slot.ARMOR, Item.Slot.BADGE, Item.Slot.HELMET, Item.Slot.SHIELD, Item.Slot.WEAPON,
]


## Tekstury warstw od spodu do wierzchu; pomija puste miejsca i rzeczy bez `worn_texture`.
static func layers(equipment: Equipment) -> Array[Texture2D]:
	var result: Array[Texture2D] = []
	for slot in DRAW_ORDER:
		var item := equipment.item_in(slot)
		if item and item.worn_texture:
			result.append(item.worn_texture)
	return result
