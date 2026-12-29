shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.08, 0.98);
const float FALLOFF = 0.0;
const float GROUND = 1.0;
const float SKY_LIGHT = 2.0;
const float BARK = 3.0;
const float WATER = 4.0;
const float CAP = 5.0;
const float STALK = 6.0;

float get_mushroom(vec3 m, float size) {
	m = m / size - vec3(0.0, 0.30, 0.0);
	return max(egg(m, vec3(0.22, 0.17, 0.22)), -m.y - 0.01 + 0.10 * length(m.xz)) * size;
}

float get_pool(vec3 s) {
	return length((s.xz - vec2(0.05, 0.20)) * vec2(0.62, 1.0)) - 0.30 - 0.10 * (cloud(vec3(s.xz * 4.0, 1.0)) - 0.5);
}

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	vec2 found = nearer(vec2(max(get_island(s), -max(get_pool(s), -s.y - 0.06)), GROUND), vec2(get_moon(p), SKY_LIGHT));
	found = nearer(found, vec2(max(get_pool(s) - 0.01, abs(s.y + 0.03) - 0.03), WATER));
	float bubbles = ball(s - vec3(0.02, 0.0, 0.26), 0.070);
	bubbles = min(bubbles, ball(s - vec3(0.20, 0.0, 0.34), 0.046));
	bubbles = min(bubbles, ball(s - vec3(-0.12, 0.0, 0.38), 0.040));
	bubbles = min(bubbles, ball(s - vec3(0.10, 0.17, 0.30), 0.034));
	found = nearer(found, vec2(bubbles, WATER));
	float bark = get_dead_tree((s - vec3(-0.30, 0.0, -0.12)) / 1.20) * 1.20;
	vec3 t = s - vec3(0.50, 0.0, -0.10);
	bark = min(bark, get_dead_tree(vec3(-t.x, t.yz) / 0.70) * 0.70);
	found = nearer(found, vec2(bark, BARK));
	vec3 a = s - vec3(0.60, 0.0, 0.30);
	vec3 b = s - vec3(-0.60, 0.0, 0.28);
	vec3 c = s - vec3(0.42, 0.0, 0.44);
	found = nearer(found, vec2(min(get_mushroom(a, 0.80), min(get_mushroom(b, 0.62), get_mushroom(c, 0.46))) * 0.8, CAP));
	float stalks = limb(a, vec3(0.0), vec3(0.0, 0.26, 0.0), 0.045, 0.035);
	stalks = min(stalks, limb(b, vec3(0.0), vec3(0.0, 0.20, 0.0), 0.036, 0.028));
	return nearer(found, vec2(min(stalks, limb(c, vec3(0.0), vec3(0.0, 0.15, 0.0), 0.028, 0.022)), STALK));
}

float relief(vec3 p, float part) {
	return part == GROUND || part == BARK ? cloud(p * 10.0) * 0.03 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_scene(p);
	if (part == SKY_LIGHT) {
		return get_moon_look(vec3(0.72, 0.84, 0.44), p);
	}
	if (part == WATER) {
		Look look = matte(vec3(0.05, 0.16, 0.02), 0.10);
		look.glow = vec3(0.24, 0.62, 0.020) * mix(0.25, 1.2, cloud(s * 5.0 + 2.0));
		return look;
	}
	if (part == CAP) {
		float spots = smoothstep(0.62, 0.70, grain(p * 20.0));
		Look look = matte(mix(vec3(0.27, 0.060, 0.30), vec3(0.62, 0.55, 0.45), spots), 0.4);
		look.skin = 0.4;
		return look;
	}
	if (part == STALK) {
		return matte(vec3(0.42, 0.37, 0.28), 0.6);
	}
	if (part == BARK) {
		Look look = matte(vec3(0.140, 0.120, 0.080) * mix(0.5, 1.3, cloud(p * 9.0)) + edge * 0.05, 0.8);
		look.color = mix(look.color, vec3(0.08, 0.15, 0.035), smoothstep(0.50, 0.62, cloud(p * 6.0 + 4.0)));
		return look;
	}
	return get_ground(vec3(0.075, 0.120, 0.040), vec3(0.14, 0.115, 0.075), s, n, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
