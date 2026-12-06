shader_type canvas_item;
// Złoty obrys 1 px wokół grafiki (wybrany płatek kwiatu walki): przezroczysty piksel, który dotyka
// bokiem nieprzezroczystego, dostaje kolor obrysu. Liczone w pikselach tekstury, bez TIME (stały efekt).
// Tekstura potrzebuje 1 px przezroczystego marginesu dookoła.

uniform vec4 outline_color : source_color = vec4(1.0, 0.82, 0.3, 1.0);  // kolor obrysu
uniform float alpha_limit = 0.5;  // od tej nieprzezroczystości piksel liczy się jako grafika

void fragment() {
	vec4 base = COLOR;
	if (base.a < alpha_limit) {
		vec2 step_px = TEXTURE_PIXEL_SIZE;
		float near = max(max(texture(TEXTURE, UV + vec2(step_px.x, 0.0)).a, texture(TEXTURE, UV - vec2(step_px.x, 0.0)).a),
				max(texture(TEXTURE, UV + vec2(0.0, step_px.y)).a, texture(TEXTURE, UV - vec2(0.0, step_px.y)).a));
		if (near >= alpha_limit) {
			base = outline_color;
		}
	}
	COLOR = base;
}
