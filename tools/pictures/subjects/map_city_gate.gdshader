shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.10, 0.98);
const float FALLOFF = 0.0;
const float GROUND = 1.0;
const float SUN = 2.0;
const float STONE = 3.0;
const float WOOD = 4.0;
const float CLOTH = 5.0;
const float FIRE = 6.0;

float get_teeth(vec3 w, float wide, float deep, float high) {
	float notch = abs(fract(w.x * 6.5) - 0.5) / 6.5 - 0.042;
	return max(max(notch, abs(w.x) - wide), max(abs(w.y - high) - 0.055, abs(w.z) - deep));
}

float get_gate_tower(vec3 t) {
	float d = block(t - vec3(0.0, 0.42, 0.0), vec3(0.175, 0.44, 0.175), 0.015);
	d = min(d, block(t - vec3(0.0, 0.87, 0.0), vec3(0.215, 0.045, 0.215), 0.012));
	return min(d, get_teeth(t, 0.21, 0.21, 0.96));
}

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	vec2 found = nearer(vec2(get_island(s), GROUND), vec2(get_moon(p), SUN));
	vec3 m = mirror(s);
	float stone = get_gate_tower(m - vec3(0.42, 0.0, 0.10));
	vec3 wall = s - vec3(0.0, 0.33, 0.06);
	float arch = wall.y > -0.05 ? length(wall.xy + vec2(0.0, 0.05)) - 0.20 : abs(wall.x) - 0.20;
	stone = min(stone, max(block(wall, vec3(0.34, 0.35, 0.13), 0.01), -arch));
	stone = min(stone, get_teeth(wall, 0.30, 0.13, 0.40));
	stone = min(stone, block(m - vec3(0.70, 0.22, -0.02), vec3(0.16, 0.26, 0.09), 0.01));
	stone += 0.014 * (cloud(s * 8.0) - 0.5);
	found = nearer(found, vec2(stone * 0.8, STONE));
	float door = max(arch + 0.01, abs(wall.z - 0.04) - 0.035) + 0.010 * step(0.42, abs(fract(s.x * 13.0) - 0.5));
	found = nearer(found, vec2(door * 0.8, WOOD));
	vec3 flag = m - vec3(0.42, 0.50, 0.295);
	float cut = -0.20 + 0.09 * (1.0 - abs(flag.x) / 0.09);
	float cloth = max(max(abs(flag.x) - 0.09, abs(flag.z - 0.012 * sin(flag.y * 20.0)) - 0.010), max(flag.y - 0.20, cut - flag.y));
	found = nearer(found, vec2(cloth * 0.7, CLOTH));
	vec3 fire = m - vec3(0.24, 0.30, 0.25);
	return nearer(found, vec2(egg(fire, vec3(0.035, 0.065, 0.035)), FIRE));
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
	if (part == SUN) {
		return get_moon_look(vec3(1.30, 0.52, 0.16), p);
	}
	if (part == FIRE) {
		return get_moon_look(vec3(1.9, 0.75, 0.14), vec3(0.5));
	}
	if (part == WOOD) {
		return matte(vec3(0.22, 0.11, 0.045) * mix(0.5, 1.3, grain(s * vec3(40.0, 6.0, 40.0))) + edge * 0.05, 0.8);
	}
	if (part == CLOTH) {
		return matte(vec3(0.34, 0.02, 0.018) * mix(0.6, 1.2, cloud(s * 9.0)) + edge * 0.08, 0.85);
	}
	if (part == STONE) {
		return matte(vec3(0.22, 0.195, 0.17) * mix(0.40, 1.35, cloud(p * 6.0)) + edge * 0.08, 0.85);
	}
	return get_ground(vec3(0.12, 0.13, 0.05), vec3(0.20, 0.15, 0.10), s, n, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
