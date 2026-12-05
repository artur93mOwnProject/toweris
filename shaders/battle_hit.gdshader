shader_type canvas_item;
// Trafienie w walce: błysk (cały sprite na chwilę w jednym jasnym kolorze, kształt zostaje)
// i znikanie pokonanego potwora ditheringiem (macierz Bayera 4×4 w pikselach tekstury, bez półprzezroczystości).
// Sterowane z kodu (BattleEffects) przez tween parametrów, więc nie zależy od TIME ani pauzy.

uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float flash : hint_range(0.0, 1.0) = 0.0;  // 0 = zwykły sprite, 1 = cały w kolorze błysku
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;  // 0 = cały widoczny, 1 = zniknął

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[y * 4 + x]) + 0.5) / 16.0;
}

void fragment() {
	vec4 base = COLOR;  // w Godot 4 COLOR to już tekstura × modulate (drugie texture() podnosi kolory do kwadratu)
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	float keep = step(dissolve, bayer4(px));
	COLOR = vec4(mix(base.rgb, flash_color.rgb, step(0.5, flash)), base.a * keep);
}
