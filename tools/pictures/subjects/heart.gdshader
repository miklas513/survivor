shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heart.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.72);
const float FALLOFF = 0.0;
const float BLOOD = 1.0;

vec3 to_heart(vec3 p) {
	return turn_y(turn_z(p, 0.05), 0.24);
}

vec2 map(vec3 p) {
	return vec2(get_heart(to_heart(p)) * 0.8, BLOOD);
}

float relief(vec3 p, float part) {
	return cloud(p * 3.5) * 0.035;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	return get_flesh(p, n);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
