shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 TINT = vec3(0.05, 0.28, 1.00);

float get_mark(vec2 p) {
	float d = stroke(p, vec2(-0.26, 0.38), vec2(0.26, 0.38));
	d = min(d, stroke(p, vec2(-0.26, 0.38), vec2(-0.26, -0.10)));
	d = min(d, stroke(p, vec2(0.26, 0.38), vec2(0.26, -0.10)));
	d = min(d, stroke(p, vec2(-0.26, -0.10), vec2(0.0, -0.46)));
	d = min(d, stroke(p, vec2(0.26, -0.10), vec2(0.0, -0.46)));
	return d;
}

#include "../rune.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
