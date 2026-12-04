// Kołysanie na wietrze (korony drzew, krzaki, trawa, kwiaty): górne rzędy pikseli przesuwają się
// w bok o całe piksele (bez rozmycia), dół (pień, korzenie) stoi. Sąsiednie rośliny kołyszą się
// w innej fazie, bo faza zależy od pozycji obiektu na mapie. Jeden materiał dla wielu obiektów.
shader_type canvas_item;

uniform float amplitude_px = 1.0;  // największe przesunięcie w pikselach (na samej górze)
uniform float speed = 1.2;  // szybkość kołysania (radiany na sekundę)
uniform float rooted_from = 0.65;  // od tej wysokości (UV.y, 0 = góra, 1 = dół) w dół nic się nie rusza
uniform float wave_length = 90.0;  // co ile pikseli mapy powtarza się faza

varying float phase;

void vertex() {
	phase = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).x / wave_length * 6.2832;
}

void fragment() {
	float weight = clamp((rooted_from - UV.y) / rooted_from, 0.0, 1.0);
	float shift = round(sin(TIME * speed + phase) * amplitude_px * weight);
	COLOR = texture(TEXTURE, UV - vec2(shift * TEXTURE_PIXEL_SIZE.x, 0.0));
}
