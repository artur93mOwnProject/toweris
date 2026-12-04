// Cienie chmur sunące po mapie: półprzezroczyste plamy z miękkim, ditherowanym brzegiem
// (wzór Bayera 4×4 przypięty do pikseli mapy, więc nie „pływa” przy ruchu kamery).
// Prostokąt z tym shaderem pokrywa całą mapę; `map_size` = jego rozmiar w pikselach.
shader_type canvas_item;

uniform sampler2D noise : repeat_enable, filter_linear;  // bezszwowy szum (NoiseTexture2D)
uniform vec2 map_size = vec2(576.0, 384.0);
uniform float cloud_size_px = 320.0;  // jak duża jest jedna „kafla” szumu na mapie
uniform vec2 wind_px = vec2(3.0, 1.0);  // przesuw chmur w pikselach na sekundę
uniform float coverage = 0.58;  // próg szumu: wyżej = mniej chmur
uniform float softness = 0.07;  // szerokość miękkiego brzegu (w wartościach szumu)
uniform vec4 shadow_color : source_color = vec4(0.067, 0.141, 0.118, 0.12);

// Próg ditheringu 0..1 dla piksela (macierz Bayera 4×4).
float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int i = x + y * 4;
	const float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[i] + 0.5) / 16.0;
}

void fragment() {
	vec2 world_px = floor(UV * map_size);
	vec2 p = (world_px - TIME * wind_px) / cloud_size_px;
	float density = smoothstep(coverage - softness, coverage + softness, texture(noise, p).r);
	float covered = step(bayer4(world_px), density);
	COLOR = vec4(shadow_color.rgb, covered * shadow_color.a);
}
