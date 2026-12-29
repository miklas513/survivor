shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"
#include "../bolt.gdshaderinc"
#include "../flame.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.88);
const float FALLOFF = 0.0;
const float CRYSTAL = 1.0;
const float IRON = 2.0;
const float TRAIL = 3.0;

vec3 to_bolt(vec3 p) {
	return turn_y(turn_z(p - vec3(0.10, 0.10, 0.10), 0.7854), 0.40);
}

float get_trail(vec3 p) {
	vec3 f = turn_z(p - vec3(0.10, 0.10, -0.05), 0.7854);
	float d = get_tongue(f, vec3(0.20, 0.30, 0.0), vec3(0.36, -0.30, 0.0), vec3(0.06, -1.14, 0.0), 0.075);
	d = min(d, get_tongue(f, vec3(-0.20, 0.30, 0.0), vec3(-0.40, -0.20, 0.0), vec3(-0.14, -1.00, 0.0), 0.075));
	d = min(d, get_tongue(f, vec3(0.34, 0.05, 0.0), vec3(0.48, -0.30, 0.0), vec3(0.34, -0.86, 0.0), 0.045));
	return min(d, get_tongue(f, vec3(-0.34, 0.10, 0.0), vec3(-0.50, -0.20, 0.0), vec3(-0.42, -0.74, 0.0), 0.045));
}

vec2 map(vec3 p) {
	vec3 s = to_bolt(p);
	vec2 found = vec2(get_bolt_shard(s), CRYSTAL);
	found = nearer(found, vec2(get_bolt_claw(s), IRON));
	return nearer(found, vec2(get_trail(p) * 0.8, TRAIL));
}

float relief(vec3 p, float part) {
	return part == IRON ? get_metal_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == IRON) {
		return aged_metal(vec3(0.46, 0.44, 0.50), p, edge);
	}
	if (part == TRAIL) {
		Look look = matte(vec3(0.06, 0.02, 0.12), 0.8);
		look.glow = vec3(0.22, 0.045, 0.62) * mix(0.35, 1.1, max(n.z, 0.0));
		return look;
	}
	Look look = get_crystal(vec3(0.15, 0.018, 0.80), p, n, edge);
	look.glow += vec3(0.36, 0.12, 1.10) * smoothstep(0.10, 0.0, abs(to_bolt(p).x)) * 0.45;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
