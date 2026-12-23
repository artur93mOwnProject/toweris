// Delikatna tęcza w mgiełce wodospadu: łuk z kilku pasm koloru, ditherowany, powoli pojawia się i znika.
// `size_px` = rozmiar prostokąta w pikselach; środek łuku leży na jego dolnej krawędzi.
shader_type canvas_item;
render_mode blend_add;

uniform vec2 size_px = vec2(72.0, 40.0);
uniform float radius_px = 34.0;
uniform float band_px = 1.6;  // grubość jednego koloru
uniform float strength = 0.3;
uniform float period = 14.0;  // co ile sekund wraca

const vec3 BANDS[6] = vec3[6](vec3(1.0, 0.25, 0.2), vec3(1.0, 0.6, 0.2), vec3(1.0, 0.95, 0.3),
		vec3(0.3, 0.9, 0.35), vec3(0.25, 0.55, 1.0), vec3(0.6, 0.3, 0.95));

float bayer4(vec2 p) {
	int i = int(mod(p.x, 4.0)) + int(mod(p.y, 4.0)) * 4;
	const float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[i] + 0.5) / 16.0;
}

void fragment() {
	vec2 px = floor(UV * size_px);
	float from_outside = radius_px - length(px - vec2(size_px.x * 0.5, size_px.y));
	float band = floor(from_outside / band_px);
	float shown = clamp(0.35 + 0.65 * sin(TIME / period * TAU), 0.0, 1.0);
	float fade = shown * clamp((size_px.y - px.y) / 14.0, 0.0, 1.0);  // końce łuku rozpływają się w mgle
	float on = step(0.0, band) * step(band, 5.0) * step(bayer4(px), fade);
	vec3 color = BANDS[int(clamp(band, 0.0, 5.0))];
	COLOR = vec4(color * strength * on, 1.0);
}
