shader_type canvas_item;
// Pancerz potwora w walce: co kilka sekund po sprite'cie przebiega ukośny, chłodny połysk
// (pasek o szerokości kilku pikseli, krok co cały piksel tekstury, bez rozmycia).

uniform vec4 sheen_color : source_color = vec4(0.88, 0.96, 1.0, 0.6);
uniform float band_px = 3.0;  // szerokość paska w pikselach tekstury
uniform float period = 2.6;  // sekundy między początkami kolejnych połysków
uniform float sweep = 0.45;  // część okresu, w której pasek przechodzi przez sprite

void fragment() {
	vec4 base = COLOR;  // w Godot 4 COLOR to już tekstura × modulate (drugie texture() podnosi kolory do kwadratu)
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 px = floor(UV * size);
	float diag = px.x + px.y;  // ukos od lewego górnego rogu
	float t = fract(TIME / period) / sweep;  // 0..1 w trakcie przejścia, potem przerwa
	float head = floor(t * (size.x + size.y + band_px)) - band_px;
	float on = step(head, diag) * step(diag, head + band_px - 1.0) * step(t, 1.0);
	COLOR = vec4(mix(base.rgb, sheen_color.rgb, on * sheen_color.a), base.a);
}
