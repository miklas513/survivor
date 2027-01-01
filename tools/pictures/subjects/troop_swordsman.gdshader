shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../sword.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.84);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float GOLD = 2.0;
const float GRIP = 3.0;
const float FIELD = 4.0;

vec3 to_shield(vec3 p) {
	return turn_y(turn_x(p - vec3(-0.22, -0.20, 0.24), -0.16), 0.32);
}

vec2 map(vec3 p) {
	vec3 s = turn_z(p - vec3(0.10, 0.06, -0.10), 0.62) + vec3(0.0, 0.55, 0.0);
	vec2 found = vec2(get_blade(s, 1.42, 0.14, 7.0), STEEL);
	found = nearer(found, vec2(get_guard(s, 0.27, 0.03) * 0.8, GOLD));
	found = nearer(found, vec2(get_grip(s, 0.28), GRIP));
	found = nearer(found, vec2(ball(s + vec3(0.0, 0.35, 0.0), 0.09), GOLD));
	vec3 q = to_shield(p);
	float across = length(q.xy);
	q.z += 0.22 * across * across;
	found = nearer(found, vec2(max(across - 0.45, abs(q.z) - 0.05) * 0.75, FIELD));
	found = nearer(found, vec2(max(abs(across - 0.43) - 0.055, abs(q.z - 0.02) - 0.07) * 0.75, STEEL));
	return nearer(found, vec2(egg(q - vec3(0.0, 0.0, 0.06), vec3(0.17, 0.17, 0.12)) * 0.8, STEEL));
}

float relief(vec3 p, float part) {
	return part == GRIP ? get_leather_relief(p) : part == FIELD ? grain(p * 22.0) * 0.008 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == FIELD) {
		vec3 q = to_shield(p);
		vec3 tone = q.x * q.y > 0.0 ? vec3(0.03, 0.10, 0.36) : vec3(0.62, 0.60, 0.54);
		return matte(tone * mix(0.55, 1.2, grain(p * 22.0)) + edge * 0.08, 0.7);
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.24, 0.11, 0.05), p, edge);
	}
	return aged_metal(part == GOLD ? vec3(0.86, 0.62, 0.26) : vec3(0.76, 0.78, 0.82), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
