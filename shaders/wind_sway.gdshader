// Kołysanie na wietrze (korony drzew, krzaki, trawa, kwiaty): cała górna część (korona) przesuwa się
// w bok o cały piksel jako jedna bryła, więc kontur korony się nie rozdziera. Dół (pień, korzenie) stoi.
// Wiatr przychodzi podmuchami z jednej strony: korona wychyla się i wraca, w nieregularnym rytmie.
// Sąsiednie rośliny mają inną fazę (zależy od pozycji na mapie). Jeden materiał dla wielu obiektów.
shader_type canvas_item;

uniform float amplitude_px = 1.0;  // wychylenie w pikselach przy najsilniejszym podmuchu
uniform float speed = 0.9;  // szybkość podmuchów (radiany na sekundę)
uniform float rooted_from = 0.65;  // od tej wysokości (UV.y, 0 = góra, 1 = dół) w dół nic się nie rusza
uniform float wave_length = 90.0;  // co ile pikseli mapy powtarza się faza
uniform float gust_threshold = 0.35;  // jak silny musi być podmuch, żeby korona się wychyliła

varying float phase;

void vertex() {
	phase = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).x / wave_length * 6.2832;
}

void fragment() {
	// dwie fale o niewspółmiernych okresach: podmuchy nie powtarzają się rytmicznie
	float t = TIME * speed + phase;
	float gust = 0.6 * sin(t) + 0.4 * sin(t * 2.37 + 1.3);  // od -1 do 1
	float strength = clamp((gust - gust_threshold) / (1.0 - gust_threshold), 0.0, 1.0);
	float shift = ceil(strength * amplitude_px - 0.001) * step(UV.y, rooted_from);
	COLOR = texture(TEXTURE, UV - vec2(shift * TEXTURE_PIXEL_SIZE.x, 0.0));
}
