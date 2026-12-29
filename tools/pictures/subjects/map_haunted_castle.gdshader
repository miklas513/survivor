shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.10, 0.98);
const float FALLOFF = 0.0;
const float GROUND = 1.0;
const float SKY_LIGHT = 2.0;
const float STONE = 3.0;
const float ROOF = 4.0;
const float WINDOW = 5.0;
const float GATE = 6.0;

float get_tower(vec3 t, float radius, float height) {
	float d = max(length(t.xz) - radius, abs(t.y - height * 0.5) - height * 0.5);
	d = min(d, max(length(t.xz) - radius - 0.035, abs(t.y - height) - 0.045));
	float notch = abs(fract(atan(t.x, t.z) / 6.2831853 * 8.0) - 0.5) - 0.25;
	return min(d, max(max(abs(length(t.xz) - radius) - 0.035, notch * radius * 0.7), abs(t.y - height - 0.08) - 0.05) * 0.8);
}

float get_roof(vec3 t, float radius, float height, float up) {
	return max((length(t.xz) - radius * (1.0 - (t.y - height) / up)) * 0.80, height - t.y);
}

float get_window(vec3 t, float radius, float y, float turn) {
	vec3 w = turn_y(t - vec3(0.0, y, 0.0), turn) - vec3(0.0, 0.0, radius);
	return max(max(abs(w.x) - 0.032, abs(w.y) - 0.055), abs(w.z) - 0.012);
}

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	vec2 found = nearer(vec2(get_island(s), GROUND), vec2(get_moon(p), SKY_LIGHT));
	vec3 keep = s - vec3(-0.02, 0.0, -0.22);
	vec3 left = s - vec3(-0.50, 0.0, 0.04);
	vec3 right = s - vec3(0.46, 0.0, 0.08);
	float stone = min(get_tower(keep, 0.235, 0.86), min(get_tower(left, 0.150, 0.56), get_tower(right, 0.160, 0.44)));
	vec3 wall = s - vec3(-0.02, 0.17, 0.20);
	stone = min(stone, block(wall, vec3(0.46, 0.19, 0.070), 0.01));
	float teeth = abs(fract(wall.x * 7.0) - 0.5) / 7.0 - 0.036;
	stone = min(stone, max(max(teeth, abs(wall.x) - 0.42), max(abs(wall.y - 0.22) - 0.045, abs(wall.z) - 0.066)));
	stone += 0.014 * (cloud(s * 8.0) - 0.5);
	found = nearer(found, vec2(stone * 0.85, STONE));
	float roofs = min(get_roof(keep, 0.215, 0.90, 0.52), get_roof(left, 0.140, 0.60, 0.40));
	found = nearer(found, vec2(roofs, ROOF));
	float windows = min(get_window(keep, 0.240, 0.66, 0.0), get_window(left, 0.155, 0.38, 0.0));
	windows = min(windows, get_window(right, 0.165, 0.28, 0.0));
	windows = min(windows, get_window(keep, 0.240, 0.46, 0.35));
	found = nearer(found, vec2(windows, WINDOW));
	vec3 g = wall - vec3(0.0, -0.05, 0.075);
	float gate = max(g.y > 0.0 ? length(g.xy) - 0.105 : abs(g.x) - 0.105, max(abs(g.z) - 0.012, -g.y - 0.14));
	return nearer(found, vec2(gate, GATE));
}

float relief(vec3 p, float part) {
	if (part == STONE) {
		vec3 s = to_scene(p);
		return cloud(p * 12.0) * 0.024 - 0.006 * smoothstep(0.16, 0.04, abs(fract(s.y * 13.0) - 0.5));
	}
	return part == GROUND ? cloud(p * 9.0) * 0.03 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_scene(p);
	if (part == SKY_LIGHT) {
		return get_moon_look(vec3(0.84, 0.78, 0.92), p);
	}
	if (part == WINDOW) {
		return get_moon_look(vec3(1.7, 0.17, 0.04), vec3(0.5));
	}
	if (part == GATE) {
		return matte(vec3(0.010, 0.006, 0.006), 0.9);
	}
	if (part == ROOF) {
		return matte(vec3(0.085, 0.050, 0.120) * mix(0.4, 1.5, grain(p * vec3(12.0, 40.0, 12.0))) + edge * 0.05, 0.6);
	}
	if (part == STONE) {
		return matte(vec3(0.200, 0.190, 0.235) * mix(0.40, 1.35, cloud(p * 6.0)) + edge * 0.07, 0.85);
	}
	return get_ground(vec3(0.075, 0.085, 0.070), vec3(0.14, 0.13, 0.15), s, n, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
