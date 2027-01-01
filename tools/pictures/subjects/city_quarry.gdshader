shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.92);
const float FALLOFF = 0.0;
const float STONE = 1.0;
const float STEEL = 2.0;
const float WOOD = 3.0;

vec3 to_pick(vec3 p) {
	return turn_z(p - vec3(0.02, 0.10, 0.34), -0.62);
}

vec2 map(vec3 p) {
	vec3 s = turn_y(turn_x(p - vec3(0.0, -0.30, -0.08), -0.30), 0.60);
	float rock = block(s, vec3(0.50, 0.40, 0.46), 0.05) + 0.07 * (cloud(s * 3.6) - 0.5);
	vec2 found = vec2(rock * 0.7, STONE);
	vec3 q = to_pick(p);
	found = nearer(found, vec2(limb(q, vec3(0.0, -0.78, 0.0), vec3(0.0, 0.66, 0.0), 0.055, 0.045), WOOD));
	float bend = q.y - 0.54 + 0.34 * q.x * q.x;
	float thick = mix(0.085, 0.018, clamp(abs(q.x) / 0.68, 0.0, 1.0));
	float head = max(max(abs(bend) - thick, abs(q.z) - thick * 0.9), abs(q.x) - 0.68);
	return nearer(found, vec2(head * 0.7, STEEL));
}

float relief(vec3 p, float part) {
	return part == STONE ? cloud(p * 8.0) * 0.04 : part == STEEL ? get_metal_relief(p) : grain(p * 30.0) * 0.006;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == STEEL) {
		return aged_metal(vec3(0.66, 0.68, 0.72), p, edge);
	}
	if (part == WOOD) {
		return matte(vec3(0.50, 0.28, 0.12) * mix(0.6, 1.2, grain(p * 26.0)) + edge * 0.06, 0.8);
	}
	Look look = matte(mix(vec3(0.22, 0.21, 0.20), vec3(0.54, 0.52, 0.48), smoothstep(0.28, 0.68, cloud(p * 4.0))), 0.85);
	look.color += edge * 0.15;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
