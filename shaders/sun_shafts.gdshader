// Smugi słońca padające skosem z lewej góry: kilka pasm jasności z ditheringiem, powoli gasną i wracają.
// Prostokąt pokrywa całą mapę; `map_size` = jego rozmiar w pikselach. Dodawane do obrazu, więc niczego nie zasłania.
shader_type canvas_item;
render_mode blend_add;

uniform vec2 map_size = vec2(576.0, 384.0);
uniform vec4 light_color : source_color = vec4(1.0, 0.9, 0.62, 1.0);
uniform float strength = 0.13;
uniform float slant = 0.6;  // o ile pikseli smuga ucieka w prawo na każdy piksel w dół
uniform float width_px = 34.0;  // szerokość smugi razem z przerwą
uniform float length_px = 330.0;  // po tylu pikselach w dół smuga gaśnie
uniform float bands = 3.0;

float bayer4(vec2 p) {
	int i = int(mod(p.x, 4.0)) + int(mod(p.y, 4.0)) * 4;
	const float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[i] + 0.5) / 16.0;
}

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void fragment() {
	vec2 px = floor(UV * map_size);
	float across = (px.x - px.y * slant) / width_px;
	float index = floor(across);
	float inside = fract(across);
	float width = 0.35 + 0.4 * hash(index + 0.5);
	float edge = clamp(min(inside, width - inside) / 0.12, 0.0, 1.0);
	float breath = 0.5 + 0.5 * sin(TIME * (0.25 + 0.2 * hash(index)) + hash(index + 9.0) * TAU);
	float on = step(0.4, hash(index + 3.0));
	float light = on * edge * breath * clamp(1.0 - px.y / length_px, 0.0, 1.0);
	light = floor(light * bands + bayer4(px)) / bands;
	COLOR = vec4(light_color.rgb * light * strength, 1.0);
}
