shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 TINT = vec3(0.62, 0.12, 1.00);

float get_mark(vec2 p) {
	float d = stroke(p, vec2(0.0, 0.46), vec2(0.28, 0.0));
	d = min(d, stroke(p, vec2(0.28, 0.0), vec2(0.0, -0.46)));
	d = min(d, stroke(p, vec2(0.0, -0.46), vec2(-0.28, 0.0)));
	d = min(d, stroke(p, vec2(-0.28, 0.0), vec2(0.0, 0.46)));
	return min(d, length(p) - 0.03);
}

#include "../rune.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
