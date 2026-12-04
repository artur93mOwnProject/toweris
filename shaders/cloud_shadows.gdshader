// Cienie chmur sunące po mapie: półprzezroczyste plamy o ostrych, pikselowych brzegach.
// Prostokąt z tym shaderem pokrywa całą mapę; `map_size` = jego rozmiar w pikselach.
shader_type canvas_item;

uniform sampler2D noise : repeat_enable, filter_linear;  // bezszwowy szum (NoiseTexture2D)
uniform vec2 map_size = vec2(576.0, 384.0);
uniform float cloud_size_px = 320.0;  // jak duża jest jedna „kafla” szumu na mapie
uniform vec2 wind_px = vec2(4.0, 1.5);  // przesuw chmur w pikselach na sekundę
uniform float coverage = 0.58;  // próg szumu: wyżej = mniej chmur
uniform vec4 shadow_color : source_color = vec4(0.067, 0.141, 0.118, 0.14);

void fragment() {
	vec2 world_px = floor(UV * map_size);  // całe piksele: brzeg cienia schodkowy, bez rozmycia
	vec2 p = (world_px - TIME * wind_px) / cloud_size_px;
	float n = texture(noise, p).r;
	COLOR = vec4(shadow_color.rgb, step(coverage, n) * shadow_color.a);
}
