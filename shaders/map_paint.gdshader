shader_type canvas_item;
// Mapa w pomniejszeniu bez drobnicy: z kilku próbek wokół piksela bierze tę najbliższą ich średniej,
// więc znikają trawki i dachówki bez rozmycia; kolory lekko przygasza, żeby znaczniki się wybijały.
// Efekt nieruchomy.

uniform float spread = 6.0;  // bok obszaru próbkowania w pikselach świata
uniform float saturation = 1.0;  // nasycenie obrazu: 1 = jak w świecie, 0 = szary

const int TAPS = 5;

void fragment() {
	vec3 samples[25];
	vec3 mean = vec3(0.0);
	for (int y = 0; y < TAPS; y++) {
		for (int x = 0; x < TAPS; x++) {
			vec2 shift = floor((vec2(float(x), float(y)) / float(TAPS - 1) - 0.5) * spread + 0.5);
			vec3 color = texture(TEXTURE, UV + shift * TEXTURE_PIXEL_SIZE).rgb;
			samples[y * TAPS + x] = color;
			mean += color;
		}
	}
	mean /= float(TAPS * TAPS);
	vec3 best = samples[0];
	for (int i = 1; i < TAPS * TAPS; i++) {
		if (distance(samples[i], mean) < distance(best, mean)) {
			best = samples[i];
		}
	}
	float grey = dot(best, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(mix(vec3(grey), best, saturation), 1.0);
}
