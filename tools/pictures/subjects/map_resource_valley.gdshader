shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.06, 0.98);
const float FALLOFF = 0.0;
const float GROUND = 1.0;
const float SKY_LIGHT = 2.0;
const float BARK = 3.0;
const float CUT = 4.0;
const float ORE = 5.0;
const float CRYSTAL = 6.0;
const float STONE = 7.0;
const float LOG_RADIUS = 0.125;
const float LOG_REACH = 0.34;

vec3 to_logs(vec3 s) {
	return turn_y(s - vec3(-0.36, 0.11, 0.16), 0.55);
}

float get_log(vec3 q) {
	return max(length(q.xy) - LOG_RADIUS, abs(q.z) - LOG_REACH) * 0.9;
}

float get_spire(vec3 s, vec3 root, float roll, float size) {
	return get_shard(turn_y(turn_z(s - root, roll), 0.5) / size, 1.0, 0.3, 0.24) * size;
}

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	vec2 found = nearer(vec2(get_island(s), GROUND), vec2(get_moon(p), SKY_LIGHT));
	vec3 q = to_logs(s);
	float logs = min(get_log(q - vec3(-0.13, 0.0, 0.0)), get_log(q - vec3(0.13, 0.0, 0.03)));
	logs = min(logs, get_log(q - vec3(0.0, 0.22, 0.0)));
	found = nearer(found, vec2(logs, abs(q.z) > LOG_REACH - 0.03 ? CUT : BARK));
	float spires = get_spire(s, vec3(0.04, 0.02, -0.28), -0.06, 0.80);
	spires = min(spires, get_spire(s, vec3(-0.12, 0.02, -0.24), -0.42, 0.52));
	spires = min(spires, get_spire(s, vec3(0.20, 0.02, -0.22), 0.44, 0.56));
	found = nearer(found, vec2(spires, CRYSTAL));
	vec3 r = s - vec3(0.46, 0.10, 0.16);
	float rock = egg(r, vec3(0.27, 0.23, 0.24)) + 0.08 * (cloud(r * 6.0) - 0.5);
	found = nearer(found, vec2(rock * 0.65, STONE));
	float ore = jewel(turn_z(r - vec3(-0.10, 0.08, 0.18), 0.5), vec3(0.13));
	ore = min(ore, jewel(turn_z(r - vec3(0.12, -0.01, 0.20), 1.1), vec3(0.12)));
	ore = min(ore, jewel(turn_z(r - vec3(0.05, 0.19, 0.06), 0.2), vec3(0.11)));
	return nearer(found, vec2(ore * 0.8, ORE));
}

float relief(vec3 p, float part) {
	if (part == BARK) {
		return grain(to_logs(to_scene(p)) * vec3(50.0, 50.0, 10.0)) * 0.014;
	}
	return part == GROUND || part == STONE ? cloud(p * 9.0) * 0.03 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_scene(p);
	if (part == SKY_LIGHT) {
		return get_moon_look(vec3(1.5, 0.95, 0.38), p);
	}
	if (part == BARK) {
		return matte(vec3(0.24, 0.13, 0.065) * mix(0.5, 1.4, grain(s * 30.0)) + edge * 0.06, 0.85);
	}
	if (part == CUT) {
		return matte(vec3(0.72, 0.45, 0.20), 0.7);
	}
	if (part == ORE) {
		return metal(vec3(0.86, 0.50, 0.25) + edge * 0.2, 0.32);
	}
	if (part == CRYSTAL) {
		return get_crystal(vec3(0.03, 0.34, 0.72), p, n, edge);
	}
	if (part == STONE) {
		return matte(vec3(0.27, 0.27, 0.30) * mix(0.5, 1.3, cloud(s * 6.0)) + edge * 0.1, 0.85);
	}
	return get_ground(vec3(0.16, 0.24, 0.055), vec3(0.20, 0.15, 0.10), s, n, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
