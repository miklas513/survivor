shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 TINT = vec3(1.00, 0.62, 0.06);

float get_mark(vec2 p) {
	float d = stroke(p, vec2(-0.24, 0.34), vec2(0.02, 0.0));
	d = min(d, stroke(p, vec2(0.02, 0.0), vec2(-0.24, -0.34)));
	d = min(d, stroke(p, vec2(0.04, 0.34), vec2(0.30, 0.0)));
	return min(d, stroke(p, vec2(0.30, 0.0), vec2(0.04, -0.34)));
}

#include "../rune.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
