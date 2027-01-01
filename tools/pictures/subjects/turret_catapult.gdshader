shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.02, 0.98);
const float FALLOFF = 0.0;
const float WOOD = 1.0;
const float IRON = 2.0;
const float STONE = 3.0;

vec3 to_machine(vec3 p) {
	return turn_y(turn_x(p - vec3(0.0, -0.50, 0.0), -0.24), 0.85);
}

float get_wheel(vec3 w) {
	float rim = max(abs(length(w.yz) - 0.19) - 0.035, abs(w.x) - 0.045);
	float spokes = min(max(abs(w.y) - 0.022, abs(w.z) - 0.19), max(abs(w.z) - 0.022, abs(w.y) - 0.19));
	return min(rim, max(spokes, abs(w.x) - 0.028));
}

vec2 map(vec3 p) {
	vec3 s = to_machine(p);
	vec3 a = vec3(abs(s.x), s.yz);
	float wood = limb(a, vec3(0.28, 0.0, -0.70), vec3(0.28, 0.0, 0.70), 0.065, 0.065);
	wood = min(wood, limb(a, vec3(0.28, 0.02, -0.52), vec3(0.28, 0.66, 0.0), 0.050, 0.050));
	wood = min(wood, limb(a, vec3(0.28, 0.02, 0.50), vec3(0.28, 0.66, 0.0), 0.050, 0.050));
	wood = min(wood, limb(s, vec3(-0.28, 0.0, 0.62), vec3(0.28, 0.0, 0.62), 0.050, 0.050));
	wood = min(wood, limb(s, vec3(0.0, 0.38, -0.34), vec3(0.0, 1.06, 0.52), 0.060, 0.045));
	wood = min(wood, get_wheel(vec3(a.x - 0.42, s.y + 0.06, abs(s.z) - 0.46)));
	vec2 found = vec2(wood, WOOD);
	float iron = limb(s, vec3(-0.38, 0.66, 0.0), vec3(0.38, 0.66, 0.0), 0.045, 0.045);
	vec3 cup = s - vec3(0.0, 1.13, 0.57);
	iron = min(iron, max(abs(ball(cup, 0.20)) - 0.020, cup.y + 0.02));
	found = nearer(found, vec2(iron * 0.8, IRON));
	float rock = ball(cup - vec3(0.0, 0.05, 0.0), 0.185) + 0.06 * (cloud(s * 5.0) - 0.5);
	rock = min(rock, block(turn_x(s - vec3(0.0, 0.28, -0.44), 0.6), vec3(0.17, 0.15, 0.15), 0.03));
	return nearer(found, vec2(rock * 0.75, STONE));
}

float relief(vec3 p, float part) {
	return part == STONE ? cloud(p * 8.0) * 0.04 : part == IRON ? get_metal_relief(p) : grain(p * 28.0) * 0.008;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == IRON) {
		return aged_metal(vec3(0.52, 0.53, 0.57), p, edge);
	}
	if (part == STONE) {
		return matte(vec3(0.30, 0.285, 0.26) * mix(0.45, 1.3, cloud(p * 6.0)) + edge * 0.12, 0.85);
	}
	return matte(vec3(0.27, 0.14, 0.055) * mix(0.55, 1.2, grain(p * 24.0)) + edge * 0.08, 0.8);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
