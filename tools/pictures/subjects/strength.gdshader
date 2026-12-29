shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../sword.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.96);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float BRASS = 2.0;
const float GRIP = 3.0;
const float STONE = 4.0;
const float RUBY = 5.0;

vec3 to_sword(vec3 p) {
	vec3 s = turn_y(turn_z(p - vec3(0.10, 0.34, 0.0), 0.16), 0.22);
	return vec3(s.x, -s.y, s.z) / 1.05;
}

vec2 map(vec3 p) {
	vec3 s = to_sword(p);
	vec2 found = vec2(get_blade(s, 1.35, 0.230, 9.0), STEEL);
	float brass = get_guard(s, 0.36, -0.06);
	brass = min(brass, egg(s - vec3(0.0, -0.50, 0.0), vec3(0.090, 0.080, 0.075)));
	found = nearer(found, vec2(brass, BRASS));
	found = nearer(found, vec2(get_grip(s, 0.42), GRIP));
	found = nearer(found, vec2(jewel(s - vec3(0.0, 0.0, 0.085), vec3(0.085, 0.085, 0.05)), RUBY));
	vec3 r = p - vec3(0.0, -0.74, 0.0);
	float rock = egg(r, vec3(0.76, 0.40, 0.46)) + 0.16 * (cloud(r * 2.4 + 2.0) - 0.5) * 2.0;
	rock = max(rock, -r.y - 0.20);
	return nearer(found, vec2(rock * 0.65, STONE));
}

float relief(vec3 p, float part) {
	if (part == STONE) {
		return cloud(p * 7.0) * 0.050;
	}
	if (part == RUBY) {
		return 0.0;
	}
	return part == GRIP ? get_leather_relief(p) : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == STEEL) {
		return aged_metal(vec3(0.70, 0.71, 0.74), p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.76, 0.48, 0.17), p, edge);
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.26, 0.120, 0.055), p, edge);
	}
	if (part == RUBY) {
		return get_gem(vec3(0.90, 0.015, 0.03), p, n, 1.0);
	}
	Look look = matte(mix(vec3(0.10, 0.10, 0.11), vec3(0.36, 0.35, 0.34), smoothstep(0.30, 0.66, cloud(p * 4.0))), 0.85);
	look.color = mix(look.color, vec3(0.075, 0.13, 0.035), smoothstep(0.52, 0.64, cloud(p * 5.0 + 13.0)) * smoothstep(0.0, 0.7, n.y));
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
