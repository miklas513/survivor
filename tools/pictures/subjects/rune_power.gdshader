shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 TINT = vec3(1.00, 0.08, 0.02);

float get_mark(vec2 p) {
	float d = stroke(p, vec2(-0.02, 0.42), vec2(-0.30, -0.18));
	d = min(d, stroke(p, vec2(0.16, 0.38), vec2(-0.16, -0.38)));
	return min(d, stroke(p, vec2(0.30, 0.18), vec2(0.02, -0.42)));
}

#include "../rune.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
