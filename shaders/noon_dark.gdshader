shader_type canvas_item;
// Nagła noc w południe (DarkNoon): ciemność na cały ekran z kołem światła wokół bohatera, brzeg ditheringiem.

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 center = vec2(240.0, 135.0);  // piksele gry
uniform float radius = 34.0;
uniform vec2 screen = vec2(480.0, 270.0);
uniform vec4 night : source_color = vec4(0.04, 0.03, 0.10, 0.94);
uniform vec4 warmth : source_color = vec4(1.0, 0.75, 0.25, 0.22);

void fragment() {
	vec2 p = floor(UV * screen);
	float d = distance(p, floor(center));
	float check = mod(p.x + p.y, 2.0);
	vec4 color = night;
	if (d < radius + check * 6.0) {
		color = vec4(warmth.rgb, d < radius * 0.6 + check * 5.0 ? warmth.a : warmth.a * 0.5);
	}
	COLOR = vec4(color.rgb, color.a * strength);
}
