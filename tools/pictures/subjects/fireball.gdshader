shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../flame.gdshaderinc"

const vec3 FRAME = vec3(0.03, 0.03, 0.88);
const float FALLOFF = 0.0;
const float ROCK = 1.0;
const float FLAME = 2.0;
const vec3 CORE = vec3(-0.30, -0.30, 0.12);

vec3 to_flight(vec3 p) {
	return turn_z(p - CORE, 0.7854);
}

float get_flames(vec3 p) {
	vec3 f = to_flight(p);
	float d = egg(f - vec3(0.0, 0.06, -0.10), vec3(0.50, 0.50, 0.36));
	d = blend(d, get_tongue(f, vec3(0.05, 0.16, -0.05), vec3(-0.12, 0.80, 0.0), vec3(0.10, 1.38, 0.0), 0.32), 0.12);
	d = blend(d, get_tongue(f, vec3(-0.30, 0.12, 0.0), vec3(-0.50, 0.55, 0.0), vec3(-0.26, 0.98, 0.0), 0.20), 0.08);
	d = blend(d, get_tongue(f, vec3(0.32, 0.12, 0.0), vec3(0.50, 0.50, 0.0), vec3(0.36, 0.92, 0.0), 0.20), 0.08);
	d = blend(d, get_tongue(f, vec3(-0.42, 0.0, 0.0), vec3(-0.60, 0.22, 0.0), vec3(-0.52, 0.52, 0.0), 0.13), 0.06);
	d = blend(d, get_tongue(f, vec3(0.42, 0.0, 0.0), vec3(0.60, 0.20, 0.0), vec3(0.58, 0.46, 0.0), 0.12), 0.06);
	return d + 0.030 * sin(f.y * 13.0 + f.x * 9.0 + 5.0 * cloud(f * 3.0)) * smoothstep(0.0, 0.5, f.y);
}

vec2 map(vec3 p) {
	vec3 c = p - CORE - vec3(-0.04, -0.04, 0.10);
	float rock = ball(c, 0.355) + 0.060 * (cloud(c * 3.2 + 5.0) - 0.5) * 2.0;
	return nearer(vec2(rock * 0.8, ROCK), vec2(get_flames(p) * 0.7, FLAME));
}

float get_crack(vec3 p) {
	return smoothstep(0.045, 0.006, abs(cloud(p * 3.4 + 7.0) - 0.5));
}

float relief(vec3 p, float part) {
	if (part == FLAME) {
		vec3 f = to_flight(p);
		return cloud(f * vec3(11.0, 3.4, 9.0)) * 0.06;
	}
	return cloud(p * 11.0) * 0.022 + get_crack(p) * 0.03;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == FLAME) {
		vec3 f = to_flight(p);
		float streak = cloud(f * vec3(10.0, 2.6, 8.0));
		float heat = pow(max(n.z, 0.0), 1.5) * mix(1.0, 0.36, smoothstep(0.1, 1.2, f.y));
		Look look = matte(vec3(0.0), 1.0);
		look.glow = get_fire(clamp(heat * mix(0.22, 1.18, streak), 0.0, 1.0));
		return look;
	}
	Look look = matte(vec3(0.040, 0.027, 0.024) * mix(0.5, 1.4, cloud(p * 9.0)), 0.7);
	look.glow = get_fire(0.80) * get_crack(p) * 0.9 + vec3(0.30, 0.055, 0.004) * edge;
	look.glow += vec3(0.40, 0.06, 0.003) * pow(1.0 - max(n.z, 0.0), 2.0);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
