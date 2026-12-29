shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"
#include "../bolt.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float CRYSTAL = 1.0;
const float GOLD = 2.0;
const float HALO = 3.0;
const float SPARK = 4.0;

vec3 to_bolt(vec3 p) {
	vec3 f = p - vec3(0.0, -1.05, 0.08);
	float turn = clamp(floor(atan(f.x, f.y) / 0.46 + 0.5), -1.0, 1.0);
	vec3 s = turn_z(f, turn * 0.46) - vec3(0.0, mix(1.03, 0.98, abs(turn)), 0.10 * (1.0 - abs(turn)));
	return s / mix(1.02, 0.84, abs(turn));
}

float get_arc(vec3 p) {
	float around = atan(p.y, p.x);
	float wave = 0.055 * sin(around * 9.0) + 0.030 * sin(around * 23.0);
	return length(vec2(length(p.xy) - 0.52 - wave, p.z - 0.02)) - 0.018;
}

vec2 map(vec3 p) {
	vec3 s = to_bolt(p);
	vec2 found = vec2(get_bolt_shard(s) * 0.75, CRYSTAL);
	found = nearer(found, vec2(get_bolt_claw(s) * 0.75, GOLD));
	found = nearer(found, vec2(get_arc(p) * 0.6, SPARK));
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.24), 0.70), HALO));
}

float relief(vec3 p, float part) {
	return part == GOLD || part == HALO ? get_metal_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	if (part == GOLD) {
		return aged_metal(vec3(0.84, 0.54, 0.17), p, edge);
	}
	if (part == SPARK) {
		Look look = matte(vec3(0.0), 1.0);
		look.glow = vec3(0.75, 0.32, 1.6);
		return look;
	}
	Look look = get_crystal(vec3(0.17, 0.020, 0.85), p, n, edge);
	look.glow += vec3(0.42, 0.14, 1.30) * smoothstep(0.11, 0.0, abs(to_bolt(p).x)) * 0.7;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
