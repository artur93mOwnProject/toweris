class_name AmbienceLayout
extends RefCounted
## Rozmiary efektów klimatu pleneru (cienie chmur, poświata, pyłki) dopasowane do mapy.

const POLLEN_PER_10K_PX := 2.0  ## ile pyłków na 10 000 pikseli mapy (480×270 ekran ≈ 26)
const MIN_POLLEN := 8
const MAX_POLLEN := 200


## Prostokąt mapy w pikselach z kratek warstwy Ground (used_rect).
static func map_rect_px(used_cells: Rect2i) -> Rect2:
	return Rect2(Vector2(used_cells.position * Grid.TILE_SIZE), Vector2(used_cells.size * Grid.TILE_SIZE))


## Liczba pyłków w powietrzu: stała gęstość niezależnie od wielkości mapy.
static func pollen_amount(map_px: Rect2) -> int:
	var amount := roundi(map_px.get_area() / 10000.0 * POLLEN_PER_10K_PX)
	return clampi(amount, MIN_POLLEN, MAX_POLLEN)
