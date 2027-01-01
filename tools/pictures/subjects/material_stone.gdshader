shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.85);
const float FALLOFF = 0.0;
const float STONE = 1.0;

vec3 to_pile(vec3 p) {
	return turn_y(turn_x(p, -0.38), 0.62);
}

float get_brick(vec3 s, vec3 at, vec3 half_size, float turn) {
	vec3 q = turn_y(s - at, turn);
	return block(q, half_size, 0.05) + 0.05 * (cloud(q * 4.0 + at * 7.0) - 0.5);
}

vec2 map(vec3 p) {
	vec3 s = to_pile(p);
	float d = get_brick(s, vec3(-0.36, -0.32, 0.0), vec3(0.33, 0.25, 0.42), 0.06);
	d = min(d, get_brick(s, vec3(0.37, -0.32, 0.03), vec3(0.33, 0.25, 0.40), -0.08));
	d = min(d, get_brick(s, vec3(0.02, 0.24, 0.0), vec3(0.36, 0.25, 0.38), 0.24));
	return vec2(d * 0.75, STONE);
}

float relief(vec3 p, float part) {
	return cloud(p * 9.0) * 0.035 + grain(p * 55.0) * 0.005;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_pile(p);
	Look look = matte(mix(vec3(0.24, 0.23, 0.215), vec3(0.58, 0.56, 0.52), smoothstep(0.28, 0.68, cloud(s * 4.0))), 0.85);
	look.color += edge * 0.16;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
