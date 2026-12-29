shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heart.gdshaderinc"

const vec3 FRAME = vec3(0.0, -0.01, 0.70);
const float FALLOFF = 0.0;
const float ENAMEL = 1.0;
const float BRASS = 2.0;

vec3 to_heart(vec3 p) {
	return turn_y(turn_z(p, 0.05), 0.24);
}

vec2 map(vec3 p) {
	vec3 h = to_heart(p);
	return nearer(vec2(get_heart(h), ENAMEL), vec2(get_heart_rim(h), BRASS));
}

float relief(vec3 p, float part) {
	return part == BRASS ? get_metal_relief(p) : cloud(p * 3.0) * 0.045 + get_crazing(p) * -0.004;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BRASS) {
		return aged_metal(vec3(0.62, 0.38, 0.17), p, edge);
	}
	return get_enamel(vec3(0.31, 0.005, 0.010), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
