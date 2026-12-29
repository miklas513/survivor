shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../cuirass.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.76);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float LEATHER = 2.0;
const float BRASS = 3.0;
const float LINING = 4.0;

vec3 to_cuirass(vec3 p) {
	return turn_x(turn_y(p - vec3(0.0, 0.03, 0.0), 0.36), -0.06);
}

vec2 map(vec3 p) {
	vec3 c = to_cuirass(p);
	vec3 q = mirror(c);
	float ridge = 0.018 * smoothstep(0.05, 0.0, abs(c.x)) * step(0.0, c.z);
	vec2 found = vec2(get_shell(c) - ridge, STEEL);
	found = nearer(found, vec2(get_opening_trim(c) * 0.8, BRASS));
	found = nearer(found, vec2(get_skirt(c, 8.4), LEATHER));
	found = nearer(found, vec2(get_pauldron(c), STEEL));
	float belt = max(abs(get_torso(c) - 0.012) - 0.026, abs(c.y + 0.335) - 0.052);
	found = nearer(found, vec2(belt, LEATHER));
	vec3 buckle = c - vec3(0.0, -0.335, 0.310);
	float frame = max(block(buckle, vec3(0.075, 0.070, 0.022), 0.015), -block(buckle, vec3(0.045, 0.040, 0.08), 0.01));
	found = nearer(found, vec2(frame, BRASS));
	float strap = max(abs(get_torso(c) - 0.014) - 0.022, abs(q.x - 0.295) - 0.058);
	strap = max(strap, 0.30 - c.y);
	found = nearer(found, vec2(strap, LEATHER));
	found = nearer(found, vec2(ball(q - vec3(0.295, 0.335, 0.300), 0.030), BRASS));
	return nearer(found, vec2(max(get_torso(c) + 0.10, c.y - 0.44), LINING));
}

float relief(vec3 p, float part) {
	vec3 c = to_cuirass(p);
	if (part == STEEL || part == BRASS) {
		float gash = smoothstep(0.012, 0.0, abs(c.y - 0.02 - c.x * 0.75)) * smoothstep(0.17, 0.10, abs(c.x - 0.20)) * step(0.0, c.z);
		return get_metal_relief(p) * 1.6 - gash * 0.012;
	}
	return get_leather_relief(p) + smoothstep(0.02, 0.0, abs(fract(atan(c.x, c.z) * 4.0) - 0.5) * 0.25) * -0.012 * step(c.y, -0.39);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == LEATHER) {
		return aged_leather(vec3(0.21, 0.095, 0.045), p, edge);
	}
	if (part == LINING) {
		return matte(vec3(0.030, 0.018, 0.012), 0.9);
	}
	return aged_metal(part == BRASS ? vec3(0.62, 0.39, 0.155) : vec3(0.56, 0.58, 0.61), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
