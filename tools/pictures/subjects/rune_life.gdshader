shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 TINT = vec3(0.10, 0.90, 0.10);

float get_mark(vec2 p) {
	p.x = abs(p.x);
	float d = stroke(p, vec2(0.0, 0.18), vec2(0.15, 0.36));
	d = min(d, stroke(p, vec2(0.15, 0.36), vec2(0.30, 0.16)));
	d = min(d, stroke(p, vec2(0.30, 0.16), vec2(0.0, -0.40)));
	return d;
}

#include "../rune.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
