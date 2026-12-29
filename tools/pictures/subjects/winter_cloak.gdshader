shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, -0.02, 0.92);
const float FALLOFF = 0.0;
const float CLOTH = 1.0;
const float FUR = 2.0;
const float SILVER = 3.0;
const float LINING = 4.0;
const float GEM = 5.0;

vec3 to_cloak(vec3 p) {
	return turn_y(p, 0.18);
}

float get_radius(float y) {
	return mix(0.66, 0.24, pow(clamp((y + 0.80) / 1.35, 0.0, 1.0), 0.75));
}

float get_folded(vec3 c) {
	float around = atan(c.x, c.z);
	float fold = 0.040 * sin(around * 15.0 + 2.0 * cloud(c * 2.0)) * smoothstep(0.5, -0.4, c.y);
	return length(c.xz * vec2(1.0, 1.35)) - get_radius(c.y) - fold;
}

vec2 map(vec3 p) {
	vec3 c = to_cloak(p);
	float shell = max(abs(get_folded(c)) - 0.028, abs(c.y + 0.12) - 0.70);
	float slit = 0.03 + 0.24 * smoothstep(0.35, -0.8, c.y);
	float opening = max(abs(c.x) - slit, -c.z);
	vec2 found = vec2(max(shell, -opening) * 0.6, CLOTH);
	found = nearer(found, vec2(max(max(get_folded(c) + 0.07, abs(c.y + 0.12) - 0.68), c.z - 0.02) * 0.6, LINING));
	float ruff = 0.030 * grain(c * 26.0) + 0.05 * cloud(c * 6.0);
	float collar = length(vec2(length(c.xz * vec2(1.0, 1.15)) - 0.33, (c.y - 0.55) * 0.95 + 0.14 * c.z)) - 0.155 - ruff;
	float hem = length(vec2(get_folded(c), c.y + 0.80)) - 0.060 - ruff;
	float edge_fur = length(vec2(abs(c.x) - slit - 0.02, get_folded(c))) - 0.034 - ruff * 0.8;
	edge_fur = max(max(edge_fur, abs(c.y + 0.12) - 0.68), -c.z);
	hem = max(hem, -max(abs(c.x) - slit, -c.z));
	found = nearer(found, vec2(min(collar, min(hem, edge_fur)) * 0.55, FUR));
	vec3 k = c - vec3(0.0, 0.36, 0.50);
	found = nearer(found, vec2(max(length(k.xy) - 0.115, abs(k.z) - 0.045), SILVER));
	return nearer(found, vec2(jewel(k - vec3(0.0, 0.0, 0.05), vec3(0.075, 0.075, 0.05)), GEM));
}

float relief(vec3 p, float part) {
	if (part == FUR) {
		return get_strands(p, 60.0, 2.0) * 0.025;
	}
	if (part == GEM) {
		return 0.0;
	}
	return part == SILVER ? get_metal_relief(p) : get_cloth_relief(p) * 0.6;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == FUR) {
		return get_hair(vec3(0.34, 0.34, 0.37), vec3(0.88, 0.88, 0.90), p, 3.0);
	}
	if (part == SILVER) {
		return aged_metal(vec3(0.66, 0.68, 0.74), p, edge);
	}
	if (part == GEM) {
		return get_gem(vec3(0.05, 0.45, 1.0), p, n, 1.1);
	}
	if (part == LINING) {
		return get_cloth(vec3(0.020, 0.030, 0.060), p, edge);
	}
	Look look = get_cloth(vec3(0.030, 0.105, 0.28), p, edge);
	vec3 c = to_cloak(p);
	float frost = smoothstep(0.50, 0.66, cloud(p * 9.0)) * smoothstep(-0.05, -0.70, c.y);
	look.color = mix(look.color, vec3(0.50, 0.66, 0.80), frost * 0.8);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
