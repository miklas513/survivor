shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.04, 0.98);
const float FALLOFF = 0.0;
const float GROUND = 1.0;
const float SKY_LIGHT = 2.0;
const float PEAK = 3.0;
const float ICE = 4.0;

float get_peak(vec3 t, float height, float wide) {
	float around = atan(t.x, t.z);
	float ridge = 0.16 * abs(sin(around * 2.5 + 0.6)) + 0.30 * (cloud(t * 3.2) - 0.5);
	return (length(t.xz) - wide * (1.0 - t.y / height) + ridge * 0.6 * (1.0 - t.y / height * 0.6)) * 0.55;
}

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	vec2 found = nearer(vec2(get_island(s), GROUND), vec2(get_moon(p), SKY_LIGHT));
	float peaks = get_peak(s - vec3(-0.26, 0.0, -0.14), 1.24, 0.62);
	peaks = min(peaks, get_peak(s - vec3(0.36, 0.0, -0.20), 0.86, 0.50));
	found = nearer(found, vec2(max(peaks, -s.y - 0.05), PEAK));
	float ice = get_shard(turn_z(s - vec3(0.10, 0.10, 0.34), 0.06), 0.56, 0.20, 0.120);
	ice = min(ice, get_shard(turn_z(s - vec3(0.28, 0.08, 0.36), 0.34), 0.36, 0.20, 0.080));
	ice = min(ice, get_shard(turn_z(s - vec3(-0.08, 0.06, 0.38), -0.32), 0.30, 0.20, 0.070));
	ice = min(ice, get_shard(turn_z(s - vec3(-0.60, 0.04, 0.20), -0.20), 0.28, 0.20, 0.065));
	return nearer(found, vec2(ice, ICE));
}

float relief(vec3 p, float part) {
	return part == ICE || part == SKY_LIGHT ? 0.0 : cloud(p * 8.0) * 0.040;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_scene(p);
	if (part == SKY_LIGHT) {
		return get_moon_look(vec3(0.70, 0.82, 0.95), p);
	}
	if (part == ICE) {
		return get_crystal(vec3(0.04, 0.34, 0.80), p, n, edge);
	}
	if (part == GROUND) {
		return get_ground(vec3(0.50, 0.58, 0.68), vec3(0.13, 0.17, 0.24), s, n, edge);
	}
	float snow = smoothstep(0.42, 0.56, s.y * 0.55 + n.y * 0.55 + 0.35 * cloud(p * 6.0));
	return matte(mix(vec3(0.095, 0.120, 0.170) * mix(0.5, 1.4, cloud(p * 6.0)), vec3(0.66, 0.74, 0.84), snow), 0.7);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
