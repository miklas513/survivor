shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../sword.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.82);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float GOLD = 2.0;
const float GRIP = 3.0;
const float FIELD = 4.0;

vec3 to_shield(vec3 p) {
	vec3 s = turn_y(turn_x(p - vec3(0.0, 0.06, 0.30), -0.10), 0.30);
	s.z += 0.30 * s.x * s.x;
	return s;
}

float get_outline(vec2 s) {
	float side = abs(s.x);
	return s.y > 0.0 ? max(side - 0.42, s.y - 0.36) : length(vec2(side + 0.55, s.y)) - 0.97;
}

vec2 get_sword(vec3 p, float lean) {
	vec3 s = turn_z(p - vec3(0.0, -0.06, -0.12 - 0.08 * sign(lean)), lean) + vec3(0.0, 0.60, 0.0);
	vec2 found = vec2(get_blade(s, 1.55, 0.115, 7.0), STEEL);
	found = nearer(found, vec2(get_guard(s, 0.25, 0.03) * 0.8, GOLD));
	found = nearer(found, vec2(get_grip(s, 0.26), GRIP));
	return nearer(found, vec2(ball(s + vec3(0.0, 0.33, 0.0), 0.085), GOLD));
}

vec2 map(vec3 p) {
	vec2 found = nearer(get_sword(p, 0.78), get_sword(p, -0.78));
	vec3 s = to_shield(p);
	float outline = get_outline(s.xy);
	float board = max(outline, abs(s.z) - 0.05);
	found = nearer(found, vec2(board * 0.7, FIELD));
	float rim = max(abs(outline + 0.03) - 0.05, abs(s.z - 0.02) - 0.075);
	float cross = max(min(abs(s.x) - 0.055, abs(s.y - 0.08) - 0.055), max(outline, abs(s.z - 0.03) - 0.05));
	found = nearer(found, vec2(min(rim, cross) * 0.7, GOLD));
	return nearer(found, vec2(egg(s - vec3(0.0, 0.08, 0.07), vec3(0.14, 0.14, 0.09)) * 0.8, STEEL));
}

float relief(vec3 p, float part) {
	return part == GRIP ? get_leather_relief(p) : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == FIELD) {
		return matte(vec3(0.03, 0.10, 0.34) * mix(0.55, 1.25, cloud(p * 6.0)) + edge * 0.10, 0.6);
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.24, 0.11, 0.05), p, edge);
	}
	return aged_metal(part == GOLD ? vec3(0.86, 0.62, 0.26) : vec3(0.76, 0.78, 0.82), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
