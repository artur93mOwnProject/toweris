shader_type canvas_item;
// Złoty środek kwiatu walki (pasek Crux): grafika napełnia się złotem od dołu całymi wierszami pikseli
// według `fill`, z zachowaniem jasności oryginału (cienie zostają cieniami). Pełny środek mieni się:
// jasny skośny pas przesuwa się po nim krokami co cały piksel. TIME płynie też w pauzie: tu to w porządku
// (środek widać tylko w walce, przy wyborze komendy).

uniform float fill : hint_range(0.0, 1.0) = 0.0;  // zapełnienie paska Crux, 0–1 (ustawia FlowerMenu)
uniform float art_top = 2.0;  // pierwszy wiersz grafiki w teksturze (piksele)
uniform float art_bottom = 32.0;  // wiersz pod ostatnim wierszem grafiki (piksele)
uniform vec4 gold_dark : source_color = vec4(0.55, 0.33, 0.06, 1.0);  // złoto w cieniu
uniform vec4 gold_light : source_color = vec4(1.0, 0.88, 0.42, 1.0);  // złoto w świetle
uniform float shine_speed = 14.0;  // pas połysku przy pełnym pasku: piksele na sekundę
uniform float shine_period = 40.0;  // co tyle pikseli wraca pas
uniform float shine_width = 3.0;  // szerokość pasa (piksele)

void fragment() {
	vec4 base = COLOR;
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	float filled_rows = floor(fill * (art_bottom - art_top) + 0.0001);
	if (base.a > 0.0 && px.y >= art_bottom - filled_rows) {
		float lum = clamp(dot(base.rgb, vec3(0.299, 0.587, 0.114)) * 1.6, 0.0, 1.0);
		vec3 gold = mix(gold_dark.rgb, gold_light.rgb, lum);
		if (fill >= 1.0) {
			float band = mod(px.x + px.y - floor(TIME * shine_speed), shine_period);
			if (band < shine_width) {
				gold = mix(gold, vec3(1.0, 0.98, 0.85), 0.6);
			}
		}
		base.rgb = gold;
	}
	COLOR = base;
}
