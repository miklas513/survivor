shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.05, 0.98);
const float FALLOFF = 0.0;
const float STONE = 1.0;
const float WOOD = 2.0;
const float ROOF = 3.0;
const float STEEL = 4.0;

vec3 to_tower(vec3 p) {
	return turn_y(turn_x(p - vec3(0.0, -0.82, 0.0), -0.24), 0.62);
}

vec2 map(vec3 p) {
	vec3 s = to_tower(p);
	vec3 a = vec3(abs(s.x), s.y, abs(s.z));
	float wide = 0.40 - 0.05 * s.y;
	float stone = block(s - vec3(0.0, 0.20, 0.0), vec3(wide, 0.22, wide), 0.03) + 0.02 * (cloud(s * 7.0) - 0.5);
	vec2 found = vec2(stone * 0.8, STONE);
	float wood = limb(a, vec3(0.28, 0.35, 0.28), vec3(0.33, 1.28, 0.33), 0.055, 0.050);
	wood = min(wood, limb(s, vec3(-0.28, 0.45, 0.28), vec3(0.28, 0.82, 0.28), 0.035, 0.035));
	wood = min(wood, limb(s, vec3(0.28, 0.45, 0.28), vec3(-0.28, 0.82, 0.28), 0.035, 0.035));
	wood = min(wood, limb(s, vec3(0.28, 0.45, -0.28), vec3(0.28, 0.82, 0.28), 0.035, 0.035));
	wood = min(wood, block(s - vec3(0.0, 0.88, 0.0), vec3(0.47, 0.045, 0.47), 0.012));
	wood = min(wood, max(block(s - vec3(0.0, 1.03, 0.0), vec3(0.47, 0.11, 0.47), 0.01), -block(s - vec3(0.0, 1.05, 0.0), vec3(0.42, 0.2, 0.42), 0.01)));
	found = nearer(found, vec2(wood, WOOD));
	float slope = max(a.x, a.z) - 0.54 * (1.0 - (s.y - 1.28) / 0.55);
	found = nearer(found, vec2(max(slope * 0.66, 1.28 - s.y), ROOF));
	vec3 q = turn_z(p - vec3(0.16, -0.18, 0.66), 0.95);
	found = nearer(found, vec2(limb(q, vec3(0.0, -0.55, 0.0), vec3(0.0, 0.48, 0.0), 0.030, 0.030), WOOD));
	float tip = max(abs(q.z) - 0.028, abs(q.x) - 0.115 * (1.0 - (q.y - 0.44) / 0.28));
	found = nearer(found, vec2(max(tip, 0.44 - q.y) * 0.7, STEEL));
	float feather = max(max(abs(q.x) - 0.10, abs(q.z) - 0.012), abs(q.y + 0.46 - abs(q.x) * 0.8) - 0.12);
	return nearer(found, vec2(feather * 0.7, ROOF));
}

float relief(vec3 p, float part) {
	return part == STONE ? cloud(p * 9.0) * 0.03 : part == STEEL ? get_metal_relief(p) : grain(p * 28.0) * 0.008;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == STEEL) {
		return aged_metal(vec3(0.72, 0.73, 0.76), p, edge);
	}
	if (part == STONE) {
		return matte(vec3(0.22, 0.21, 0.20) * mix(0.45, 1.3, cloud(p * 6.0)) + edge * 0.1, 0.85);
	}
	if (part == ROOF) {
		return matte(vec3(0.27, 0.035, 0.02) * mix(0.45, 1.3, grain(p * vec3(14.0, 30.0, 14.0))) + edge * 0.08, 0.7);
	}
	return matte(vec3(0.26, 0.135, 0.055) * mix(0.55, 1.2, grain(p * 24.0)) + edge * 0.08, 0.8);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
