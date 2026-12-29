shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"
#include "../flame.gdshaderinc"
#include "../ember.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.10, 0.98);
const float FALLOFF = 0.0;
const float ROCK = 1.0;
const float FLAME = 2.0;
const float LAVA = 3.0;

float get_flow(vec3 s) {
	float around = s.x + 0.10 * sin(s.y * 8.0) - 0.02;
	float wide = mix(0.17, 0.055, smoothstep(0.0, 0.70, s.y));
	float second = s.x + 0.34 * (0.75 - s.y) + 0.05 * sin(s.y * 11.0);
	return min(abs(around) - wide, max(abs(second) - 0.035, s.y - 0.70));
}

float get_volcano(vec3 s) {
	vec3 v = s - vec3(0.0, 0.0, -0.10);
	float ridge = 0.20 * (cloud(vec3(normalize(v.xz + 0.001) * 3.0, v.y * 2.0)) - 0.5) * 2.0;
	float d = length(v.xz) - mix(0.74, 0.20, pow(clamp(v.y / 0.86, 0.0, 1.0), 0.62)) + ridge * 0.5;
	d = max(d, v.y - 0.80 - 0.10 * (cloud(v * 5.0) - 0.5));
	d = max(d, -(length(v.xz) - 0.15 + (0.86 - v.y) * 0.30));
	return max(d, -v.y - 0.04) * 0.55;
}

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	float rock = min(get_volcano(s), get_island(s));
	float flow = max(get_flow(s), max(-s.z - 0.1, abs(rock) - 0.020));
	vec2 found = nearer(vec2(rock, ROCK), vec2(flow * 0.6, LAVA));
	vec3 f = s - vec3(0.0, 0.74, -0.10);
	float flames = get_tongue(f, vec3(0.0, 0.0, 0.0), vec3(-0.14, 0.34, 0.0), vec3(0.08, 0.70, 0.0), 0.155);
	flames = blend(flames, get_tongue(f, vec3(-0.06, 0.0, 0.0), vec3(-0.30, 0.20, 0.0), vec3(-0.20, 0.46, 0.0), 0.095), 0.05);
	flames = blend(flames, get_tongue(f, vec3(0.06, 0.0, 0.0), vec3(0.28, 0.18, 0.0), vec3(0.24, 0.44, 0.0), 0.095), 0.05);
	return nearer(found, vec2(flames * 0.75, FLAME));
}

float relief(vec3 p, float part) {
	if (part == FLAME) {
		return get_flame_relief(p);
	}
	return part == ROCK ? cloud(p * 8.0) * 0.055 : cloud(p * 9.0) * 0.02;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_scene(p);
	if (part == FLAME) {
		return get_flame(p, n, smoothstep(0.80, 1.40, s.y));
	}
	if (part == LAVA) {
		Look look = matte(vec3(0.0), 1.0);
		look.glow = get_fire(clamp(0.42 + 0.75 * (cloud(s * vec3(9.0, 4.0, 9.0)) - 0.4) - get_flow(s) * 2.0, 0.0, 1.0));
		return look;
	}
	Look look = matte(vec3(0.115, 0.080, 0.080) * mix(0.35, 1.6, cloud(p * 6.0)) + edge * 0.05, 0.8);
	look.glow = vec3(0.60, 0.10, 0.005) * exp(-max(get_flow(s), 0.0) * 13.0) * step(0.0, s.z + 0.1) * 0.8;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
