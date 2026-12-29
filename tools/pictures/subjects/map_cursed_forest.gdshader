shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.06, 0.98);
const float FALLOFF = 0.0;
const float GROUND = 1.0;
const float SKY_LIGHT = 2.0;
const float NEEDLES = 3.0;
const float BARK = 4.0;
const float EYES = 5.0;

float get_fir(vec3 t, float size) {
	t /= size;
	float around = atan(t.x, t.z);
	float d = 1.0;
	for (int i = 0; i < 4; i++) {
		float base = 0.20 + 0.24 * float(i);
		float wide = 0.42 - 0.085 * float(i);
		float up = t.y - base;
		float ragged = 0.050 * sin(around * 9.0 + float(i) * 2.0) + 0.030 * sin(around * 21.0);
		float cone = (length(t.xz) - (wide + ragged) * (1.0 - up / 0.42)) * 0.70;
		d = min(d, max(cone, -up + 0.12 * length(t.xz)));
	}
	return d * size * 0.75;
}

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	vec2 found = nearer(vec2(get_island(s), GROUND), vec2(get_moon(p), SKY_LIGHT));
	found = nearer(found, vec2(get_fir(s - vec3(-0.30, 0.0, -0.05), 1.10), NEEDLES));
	found = nearer(found, vec2(get_fir(s - vec3(0.14, 0.0, -0.38), 0.80), NEEDLES));
	float bark = get_dead_tree((s - vec3(0.36, 0.0, 0.12)) / 0.84) * 0.84;
	bark = min(bark, limb(s, vec3(-0.30, 0.0, -0.05), vec3(-0.30, 0.4, -0.05), 0.065, 0.05));
	found = nearer(found, vec2(bark, BARK));
	vec3 e = s - vec3(0.02, 0.12, 0.34);
	return nearer(found, vec2(ball(vec3(abs(e.x) - 0.055, e.yz), 0.026), EYES));
}

float relief(vec3 p, float part) {
	if (part == NEEDLES) {
		return grain(p * vec3(34.0, 16.0, 34.0)) * 0.024;
	}
	return part == GROUND ? cloud(p * 9.0) * 0.03 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_scene(p);
	if (part == SKY_LIGHT) {
		return get_moon_look(vec3(0.78, 0.86, 0.72), p);
	}
	if (part == EYES) {
		return get_moon_look(vec3(1.6, 0.12, 0.03), vec3(0.5));
	}
	if (part == NEEDLES) {
		return matte(vec3(0.030, 0.105, 0.070) * mix(0.4, 1.7, grain(p * vec3(34.0, 16.0, 34.0))) + edge * 0.03, 0.8);
	}
	if (part == BARK) {
		return matte(vec3(0.150, 0.110, 0.090) * mix(0.5, 1.3, cloud(p * 9.0)) + edge * 0.05, 0.8);
	}
	return get_ground(vec3(0.055, 0.115, 0.045), vec3(0.17, 0.13, 0.10), s, n, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
