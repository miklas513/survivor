shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../hand.gdshaderinc"

const vec3 FRAME = vec3(-0.05, 0.10, 0.98);
const float FALLOFF = 0.0;
const float LEATHER = 1.0;
const float SILVER = 2.0;
const float CRYSTAL = 3.0;

vec3 to_glove(vec3 p) {
	return turn_z(turn_y(p - vec3(0.02, -0.06, 0.0), 0.30), 0.14);
}

float get_shard(vec3 g, vec3 foot, vec3 way, float height, float width) {
	way = normalize(way);
	vec3 side = normalize(cross(way, vec3(0.31, 0.12, 0.94)));
	vec3 q = g - foot;
	vec3 s = vec3(dot(q, side), dot(q, way), dot(q, cross(side, way)));
	float hex = max(abs(s.x) * 0.866 + abs(s.z) * 0.5, abs(s.z));
	float tip = hex + max(s.y - height * 0.62, 0.0) * width / (height * 0.38);
	return max(tip - width, -s.y) * 0.72;
}

vec2 map(vec3 p) {
	vec3 g = to_glove(p);
	vec2 found = vec2(get_hand(g), LEATHER);
	float shards = 10.0;
	for (int i = 0; i < 5; i++) {
		Finger finger = FINGERS[i];
		vec3 way = normalize(finger.lean) + vec3(0.0, 0.0, 0.42);
		vec3 joint = get_knuckle(finger);
		shards = min(shards, get_shard(g, joint + vec3(0.0, 0.0, 0.055), way, finger.reach * 1.10, finger.thickness * 1.32));
		shards = min(shards, get_shard(g, joint + vec3(finger.thickness * 0.6, 0.0, 0.05), way + vec3(0.35, 0.0, 0.3), finger.reach * 0.40, finger.thickness * 0.55));
	}
	shards = min(shards, get_shard(g, vec3(0.02, -0.02, 0.08), vec3(-0.15, 0.55, 1.0), 0.34, 0.095));
	shards = min(shards, get_shard(g, vec3(0.12, 0.04, 0.08), vec3(0.55, 0.45, 0.9), 0.25, 0.060));
	shards = min(shards, get_shard(g, vec3(-0.10, 0.03, 0.08), vec3(-0.75, 0.35, 0.8), 0.25, 0.062));
	shards = min(shards, get_shard(g, vec3(0.04, -0.12, 0.08), vec3(0.25, -0.65, 0.9), 0.22, 0.055));
	found = nearer(found, vec2(shards, CRYSTAL));
	found = nearer(found, vec2(get_cuff(g, -0.64, 0.28, 0.018), LEATHER));
	found = nearer(found, vec2(min(get_cuff(g, -0.885, 0.048, 0.036), get_cuff(g, -0.40, 0.040, 0.034)), SILVER));
	return found;
}

float relief(vec3 p, float part) {
	if (part == CRYSTAL) {
		return 0.0;
	}
	return part == SILVER ? get_metal_relief(p) : get_leather_relief(to_glove(p));
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == CRYSTAL) {
		Look look = get_gem(vec3(0.42, 0.07, 0.78), p, n, 0.55);
		look.glow += vec3(0.35, 0.16, 0.50) * edge * 0.35;
		return look;
	}
	if (part == SILVER) {
		return aged_metal(vec3(0.55, 0.52, 0.60), p, edge);
	}
	return aged_leather(vec3(0.058, 0.026, 0.090), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
