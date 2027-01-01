shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 TINT = vec3(0.03, 0.80, 0.75);

float get_mark(vec2 p) {
	p.y = abs(p.y) - 0.18;
	float d = stroke(p, vec2(-0.32, -0.08), vec2(-0.12, 0.10));
	d = min(d, stroke(p, vec2(-0.12, 0.10), vec2(0.10, -0.08)));
	d = min(d, stroke(p, vec2(0.10, -0.08), vec2(0.30, 0.10)));
	return d;
}

#include "../rune.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
