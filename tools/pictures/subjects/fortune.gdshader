shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../orb.gdshaderinc"

const vec3 FRAME = vec3(0.02, 0.04, 0.86);
const float FALLOFF = 0.0;
const float LEAF = 1.0;
const float BRASS = 2.0;
const float STEM = 3.0;
const float QUARTER = 1.57079633;
const vec3 HUB = vec3(0.0, 0.14, 0.0);

vec3 to_leaf(vec3 p) {
	vec3 c = turn_z(p - HUB, 0.7854 + 0.10);
	float turn = floor(atan(c.x, c.y) / QUARTER + 0.5) * QUARTER;
	return turn_x(turn_z(c, turn), -0.22);
}

float get_clover(vec3 l) {
	vec2 q = vec2(abs(l.x), l.y);
	float outline = length(q - vec2(0.165, 0.430)) - 0.195;
	float lower = max(q.x * 0.80 - q.y * 0.60 - 0.010, q.y - 0.42);
	float heart = min(outline, max(lower, q.x - 0.36));
	float swell = 0.10 * (1.0 - smoothstep(0.0, 0.36, q.x)) - 0.05;
	return max(heart, abs(l.z + swell - 0.03 * sin(q.y * 7.0)) - 0.030) * 0.65;
}

vec2 map(vec3 p) {
	vec2 found = vec2(get_clover(to_leaf(p)), LEAF);
	vec2 stem = bow(p, HUB, vec3(-0.02, -0.40, 0.0), vec3(0.22, -0.74, 0.0));
	found = nearer(found, vec2(stem.x - mix(0.040, 0.052, stem.y), STEM));
	float brass = hoop(turn_x(p - HUB - vec3(0.0, 0.0, 0.06), 1.5708), 0.085, 0.030);
	brass = min(brass, egg(p - HUB - vec3(0.0, 0.0, 0.06), vec3(0.060, 0.060, 0.05)));
	return nearer(found, vec2(brass, BRASS));
}

float relief(vec3 p, float part) {
	if (part == LEAF) {
		vec3 l = to_leaf(p);
		return 0.0018 * sin((abs(l.x) * 1.1 - l.y) * 70.0) + 0.016 * smoothstep(0.025, 0.0, abs(l.x));
	}
	return get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BRASS) {
		return aged_metal(vec3(0.84, 0.55, 0.18), p, edge);
	}
	if (part == STEM) {
		return get_leaf_look(vec3(0.10, 0.20, 0.045), p, edge);
	}
	vec3 l = to_leaf(p);
	float pale = smoothstep(0.05, 0.0, abs(length(l.xy - vec2(0.0, 0.02)) - 0.34 + abs(l.x) * 0.5));
	return get_leaf_look(mix(vec3(0.030, 0.17, 0.040), vec3(0.20, 0.38, 0.13), pale * 0.7), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
