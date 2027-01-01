shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.02, 0.90);
const float FALLOFF = 0.0;
const float CRYSTAL = 1.0;
const float STONE = 2.0;

float get_spire(vec3 p, vec3 root, float roll, float tilt, float size) {
	vec3 s = turn_y(turn_x(turn_z(p - root, roll), tilt), 0.5) / size;
	return get_shard(s, 1.0, 0.35, 0.235) * size;
}

vec2 map(vec3 p) {
	float d = get_spire(p, vec3(0.0, -0.45, 0.0), -0.06, 0.0, 1.30);
	d = min(d, get_spire(p, vec3(-0.22, -0.48, 0.12), -0.52, 0.10, 0.92));
	d = min(d, get_spire(p, vec3(0.24, -0.48, 0.10), 0.50, 0.06, 1.00));
	d = min(d, get_spire(p, vec3(-0.06, -0.52, 0.30), -0.20, -0.30, 0.62));
	d = min(d, get_spire(p, vec3(0.20, -0.54, 0.34), 0.24, -0.35, 0.50));
	vec3 r = p - vec3(0.0, -0.64, 0.04);
	float rock = egg(r, vec3(0.70, 0.24, 0.48)) + 0.14 * (cloud(r * 3.5 + 2.0) - 0.5);
	return nearer(vec2(d, CRYSTAL), vec2(rock * 0.65, STONE));
}

float relief(vec3 p, float part) {
	return part == CRYSTAL ? cloud(p * 7.0) * 0.010 : cloud(p * 8.0) * 0.045;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == CRYSTAL) {
		Look look = get_crystal(vec3(0.03, 0.34, 0.72), p, n, edge);
		look.glow += vec3(0.02, 0.16, 0.30) * smoothstep(0.2, -0.5, p.y);
		return look;
	}
	Look look = matte(mix(vec3(0.10, 0.10, 0.12), vec3(0.34, 0.34, 0.37), smoothstep(0.30, 0.66, cloud(p * 4.0))), 0.85);
	look.color += edge * 0.12;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
