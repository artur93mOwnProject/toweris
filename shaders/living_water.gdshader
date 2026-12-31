// Żywa woda: tekstura sprite'a to nie obrazek, tylko maska z WaterMask (R = woda, G = odległość od brzegu,
// B = odległość od brzegu powyżej; piksele × 4 / 255). Z niej liczymy płyciznę i głębię, odbicie brzegu, siatkę
// światła na dnie, fale, pianę przy brzegu, kręgi pod wodospadem i błyski słońca. Wszystko w całych pikselach mapy,
// przejścia ditheringiem, a czas skacze `steps_per_second` razy na sekundę, jak ręcznie rysowana animacja.
shader_type canvas_item;

uniform vec4 shallow_color : source_color = vec4(0.22, 0.72, 0.93, 1.0);
uniform vec4 middle_color : source_color = vec4(0.05, 0.53, 0.94, 1.0);
uniform vec4 deep_color : source_color = vec4(0.01, 0.38, 0.84, 1.0);
uniform vec4 light_color : source_color = vec4(0.45, 0.83, 1.0, 1.0);
uniform vec4 foam_color : source_color = vec4(0.98, 0.98, 0.97, 1.0);
uniform vec4 reflection_color : source_color = vec4(0.05, 0.36, 0.52, 1.0);  // brzeg odbity w wodzie
uniform float deep_from_px = 26.0;  // od tylu pikseli od brzegu jest najgłębiej
uniform float mask_range = 63.75;  // ile pikseli znaczy G i B maski równe 1 (WaterMask.SCALE)
uniform float dither_width = 1.0;  // szerokość ditheringu między tonami: mniej = czystsze plamy
uniform float shelf_px = 12.0;  // jak mocno falują granice tonów
uniform vec4 abyss_color : source_color = vec4(0.01, 0.27, 0.66, 1.0);  // otwarte morze (mapa świata)
uniform float abyss_from_px = 100000.0;  // od tylu pikseli od brzegu; domyślnie nigdy
uniform float reflection_px = 8.0;  // jak daleko sięga odbicie brzegu
uniform float steps_per_second = 8.0;
uniform vec2 fall_px = vec2(-1000.0);  // gdzie wodospad wpada do wody (piksele mapy)
uniform float rings_px = 78.0;  // zasięg kręgów pod wodospadem
uniform float churn_px = 34.0;  // zasięg kipieli: piany, która rozpływa się od wodospadu

float bayer4(vec2 p) {
	int i = int(mod(p.x, 4.0)) + int(mod(p.y, 4.0)) * 4;
	const float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[i] + 0.5) / 16.0;
}

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Krótka kreska fali: na siatce, w każdym oczku o innej porze pojawia się, rośnie, płynie w bok i znika.
float dash(vec2 px, float t) {
	const vec2 GRID = vec2(18.0, 6.0);
	float row = floor(px.y / GRID.y);
	vec2 shifted = px + vec2(floor(hash(vec2(row, 3.0)) * GRID.x), 0.0);
	vec2 cell = floor(shifted / GRID);
	vec2 local = shifted - cell * GRID;
	float life = fract(t * 0.22 + hash(cell));
	float size = floor(sin(life * PI) * (3.0 + 4.0 * hash(cell + 7.0)));
	float start = 2.0 + floor(life * 5.0) + floor(hash(cell + 13.0) * 4.0);
	float on = step(0.45, hash(cell + 21.0)) * step(local.y, 2.5) * step(1.5, local.y);
	return on * step(start, local.x) * step(local.x, start + size - 1.0);
}

// Błysk słońca: krzyżyk, który na chwilę rośnie i gaśnie.
float sparkle(vec2 px, float t) {
	const vec2 GRID = vec2(29.0, 21.0);
	vec2 cell = floor(px / GRID);
	float turn = t * 0.35 + hash(cell) * 9.0;
	vec2 spot = 4.0 + floor(vec2(hash(cell + floor(turn)), hash(cell + floor(turn) + 5.0)) * (GRID - 8.0));
	vec2 d = abs(px - cell * GRID - spot);
	float life = fract(turn) / 0.28;
	float arm = life < 1.0 ? floor(sin(life * PI) * 2.9) : -1.0;
	return step(min(d.x, d.y), 0.5) * step(max(d.x, d.y), arm);
}

// Kipiel pod wodospadem: smugi piany płynące promieniście na zewnątrz, przy samej wodzie gęste, dalej rzadkie.
// 0 = nic, 1 = jasna woda, 2 = cień piany, 3 = piana.
float churn(vec2 px, float t) {
	vec2 q = (px - fall_px) * vec2(0.8, 1.35);
	float r = length(q);
	if (r > churn_px) {
		return 0.0;
	}
	float angle = atan(q.x, q.y);
	float streaks = noise(vec2(angle * 5.0, r / 5.0 - t * 2.6));
	float bubbles = noise(px / 2.5 + vec2(0.0, -t * 3.0));
	float foam = 0.6 * streaks + 0.4 * bubbles - 0.12 - 0.62 * r / churn_px;
	if (foam < 0.0) {
		return 0.0;
	}
	float curls = noise(px / vec2(3.5, 2.5) - vec2(0.0, t * 2.2));  // kłęby: jasny grzbiet, niebieskawy cień
	return foam < 0.07 ? 1.0 : (curls < 0.46 ? 2.0 : 3.0);
}

void fragment() {
	vec4 mask = texture(TEXTURE, UV);
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	float t = floor(TIME * steps_per_second) / steps_per_second;
	float shore = mask.g * mask_range;
	float bank_above = mask.b * mask_range;
	float dither = bayer4(px);

	float swell = noise(px / vec2(26.0, 12.0) + vec2(t * 0.12, t * 0.05)) - 0.5;
	float depth = clamp((shore + swell * shelf_px) / deep_from_px, 0.0, 1.0) * 2.0;
	float tone = floor(depth + 0.5 + (dither * 0.999 - 0.5) * dither_width);
	vec3 color = tone < 0.5 ? shallow_color.rgb : (tone < 1.5 ? middle_color.rgb : deep_color.rgb);
	float abyss = (shore + (noise(px / vec2(90.0, 60.0)) - 0.5) * abyss_from_px * 0.7) / abyss_from_px - 1.0;
	if (abyss * 6.0 > (dither - 0.5) * dither_width) {
		color = abyss_color.rgb;
	}

	float reach = reflection_px + floor(2.0 * sin(px.x * 0.4 + t * 2.0));
	if (bank_above < reach && dither < 1.0 - 0.7 * bank_above / reach) {
		color = mix(color, reflection_color.rgb, 0.6);
	}

	vec2 net = px / vec2(10.0, 6.0);
	float web = abs(noise(net + vec2(t * 0.35, t * 0.12)) - noise(net + vec2(17.0 - t * 0.3, 9.0 + t * 0.15)));
	if (web < 0.05 * (1.0 - clamp(shore / deep_from_px, 0.0, 1.0))) {
		color = mix(color, light_color.rgb, 0.7);
	}
	if (dash(px, t) > 0.5) {
		color = light_color.rgb;
	}

	float line = 3.0 + 1.6 * sin(t * 1.1 + noise(px / 22.0) * 9.0);
	if (abs(shore - line) < 0.6 && noise(px / 6.0 + vec2(t * 0.2, 0.0)) > 0.42) {
		color = mix(light_color.rgb, foam_color.rgb, 0.6);
	}

	float ring = length((px - fall_px) * vec2(1.0, 1.9));
	float wave = fract(ring / 12.0 - t * 0.75);
	if (ring < rings_px && wave < 0.14 && dither < 1.1 - ring / rings_px) {
		color = ring < rings_px * 0.4 ? foam_color.rgb : light_color.rgb;
	}
	float boil = churn(px, t);
	if (boil > 0.5) {
		color = mix(light_color.rgb, foam_color.rgb, (boil - 1.0) * 0.5);
	}
	if (shore > 4.0 && sparkle(px, t) > 0.5) {
		color = foam_color.rgb;
	}
	COLOR = vec4(color, step(0.5, mask.r));
}
