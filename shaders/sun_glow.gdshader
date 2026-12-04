// Ciepła poświata słońca z jednego rogu ekranu (dodawana do obrazu), w kilku pasmach jak w pixel arcie.
// Liczona względem ekranu (SCREEN_UV), więc przy ruchu kamery słońce zostaje w tym samym rogu.
shader_type canvas_item;
render_mode blend_add;

uniform vec2 sun_screen_pos = vec2(-0.1, -0.2);  // pozycja słońca w ułamkach ekranu (poza ekranem: lewy górny róg)
uniform float radius = 1.1;  // zasięg poświaty w ułamkach szerokości ekranu
uniform vec4 glow_color : source_color = vec4(1.0, 0.86, 0.55, 1.0);
uniform float strength = 0.09;
uniform float bands = 4.0;  // liczba pasm jasności

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;  // wysokość / szerokość ekranu
	vec2 d = (SCREEN_UV - sun_screen_pos) * vec2(1.0, aspect);
	float v = clamp(1.0 - length(d) / radius, 0.0, 1.0);
	v = floor(v * bands) / bands;
	COLOR = vec4(glow_color.rgb * v * strength, 1.0);
}
