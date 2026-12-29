shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.98);
const float FALLOFF = 0.0;
const float GROUND = 1.0;
const float SKY_LIGHT = 2.0;
const float STONE = 3.0;
const float DARK = 4.0;
const float GOLD = 5.0;

float get_pyramid(vec3 t, float size) {
	vec3 q = abs(turn_y(t, 0.55));
	float step_height = 0.115 * size;
	float row = (floor(t.y / step_height) + 0.5) * step_height;
	float d = max(max(q.x, q.z) - (0.60 * size - row * 0.62), t.y - 0.86 * size);
	return max(d, -t.y - 0.05) * 0.8;
}

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	vec2 found = nearer(vec2(get_island(s), GROUND), vec2(get_moon(p), SKY_LIGHT));
	vec3 t = s - vec3(-0.14, 0.0, -0.12);
	float stone = get_pyramid(t, 1.0);
	stone = min(stone, get_pyramid(s - vec3(0.52, 0.0, 0.14), 0.42));
	vec3 g = turn_y(t, 0.55) - vec3(0.0, 0.14, 0.56);
	float gate = block(g, vec3(0.165, 0.20, 0.11), 0.01);
	stone = min(stone, gate);
	stone = min(stone, block(g - vec3(0.0, 0.20, 0.02), vec3(0.200, 0.035, 0.12), 0.01));
	vec3 o = s - vec3(-0.64, 0.0, 0.22);
	stone = min(stone, max(max(abs(o.x), abs(o.z)) - 0.075 + o.y * 0.06, abs(o.y - 0.26) - 0.30) * 0.9);
	found = nearer(found, vec2(stone + 0.012 * (cloud(s * 9.0) - 0.5), STONE));
	found = nearer(found, vec2(block(g - vec3(0.0, -0.05, 0.10), vec3(0.085, 0.145, 0.02), 0.005), DARK));
	float gold = max(max(abs(o.x), abs(o.z)) - 0.075 + max(o.y - 0.56, 0.0) * 0.6, abs(o.y - 0.61) - 0.06) * 0.8;
	vec3 cap = turn_y(t, 0.55) - vec3(0.0, 0.84, 0.0);
	gold = min(gold, max((max(abs(cap.x), abs(cap.z)) - 0.13 + cap.y * 0.75) * 0.75, -cap.y));
	return nearer(found, vec2(gold, GOLD));
}

float relief(vec3 p, float part) {
	if (part == GROUND) {
		vec3 s = to_scene(p);
		return 0.010 * sin(s.z * 34.0 + s.x * 9.0 + 4.0 * cloud(s * 3.0)) * step(-0.05, s.y) + cloud(p * 9.0) * 0.02;
	}
	return part == STONE ? cloud(p * 12.0) * 0.022 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_scene(p);
	if (part == SKY_LIGHT) {
		return get_moon_look(vec3(1.30, 0.55, 0.10), p);
	}
	if (part == DARK) {
		Look look = matte(vec3(0.0), 1.0);
		look.glow = vec3(0.02, 0.42, 0.34) * smoothstep(0.34, 0.02, s.y) + 0.004;
		return look;
	}
	if (part == GOLD) {
		return aged_metal(vec3(0.95, 0.62, 0.20), p, edge);
	}
	if (part == STONE) {
		return matte(vec3(0.42, 0.27, 0.135) * mix(0.45, 1.3, cloud(p * 6.0)) + edge * 0.06, 0.85);
	}
	return get_ground(vec3(0.44, 0.29, 0.14), vec3(0.25, 0.15, 0.085), s, n, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
