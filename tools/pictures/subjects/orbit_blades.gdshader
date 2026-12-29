shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../sword.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.08, 0.98);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float BRASS = 2.0;
const float GRIP = 3.0;
const float ORBIT = 4.0;
const float THIRD = 2.0943951;

vec3 to_blade(vec3 p) {
	float turn = floor(atan(p.x, p.y) / THIRD + 0.5) * THIRD;
	return turn_y(turn_z(p, turn) - vec3(0.0, 0.30, 0.05), 0.35);
}

vec2 map(vec3 p) {
	vec3 s = to_blade(p);
	vec2 found = vec2(get_blade(s, 0.66, 0.205, 3.0) * 0.8, STEEL);
	found = nearer(found, vec2(get_guard(s, 0.24, 0.07) * 0.8, BRASS));
	found = nearer(found, vec2(get_grip(s, 0.20) * 0.8, GRIP));
	found = nearer(found, vec2(egg(p - vec3(0.0, 0.0, 0.03), vec3(0.115, 0.115, 0.085)), BRASS));
	float along = fract(atan(p.x, p.y) / THIRD);
	float ring = abs(length(p.xy) - 0.66) - 0.040 * smoothstep(0.10, 0.75, along) * smoothstep(0.90, 0.84, along) + 0.002;
	return nearer(found, vec2(max(ring, abs(p.z + 0.10) - 0.015) * 0.7, ORBIT));
}

float relief(vec3 p, float part) {
	return part == GRIP ? get_leather_relief(p) : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == ORBIT) {
		Look look = matte(vec3(0.05, 0.12, 0.18), 0.6);
		look.glow = vec3(0.05, 0.26, 0.42) * mix(0.5, 1.5, fract(atan(p.x, p.y) / THIRD));
		return look;
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.17, 0.075, 0.25), p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.74, 0.48, 0.17), p, edge);
	}
	Look look = aged_metal(vec3(0.58, 0.72, 0.84), p, edge);
	look.glow = vec3(0.03, 0.20, 0.34) * smoothstep(0.10, 0.0, abs(to_blade(p).x)) * 0.8;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
