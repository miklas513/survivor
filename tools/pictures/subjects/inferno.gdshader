shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../flame.gdshaderinc"
#include "../ember.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float ROCK = 1.0;
const float FLAME = 2.0;
const float HALO = 3.0;
const vec3 CORE = vec3(0.0, -0.26, 0.12);

float get_flames(vec3 f) {
	vec3 q = vec3(f.x + 0.05 * sin(f.y * 7.0), f.yz);
	float d = egg(q - vec3(0.0, 0.02, -0.06), vec3(0.58, 0.52, 0.38));
	d = blend(d, get_tongue(q, vec3(0.02, 0.20, 0.0), vec3(-0.16, 0.70, 0.0), vec3(0.08, 1.22, 0.0), 0.32), 0.12);
	d = blend(d, get_tongue(q, vec3(-0.34, 0.12, 0.0), vec3(-0.62, 0.48, 0.0), vec3(-0.34, 0.96, 0.0), 0.21), 0.08);
	d = blend(d, get_tongue(q, vec3(0.36, 0.12, 0.0), vec3(0.62, 0.50, 0.0), vec3(0.42, 0.98, 0.0), 0.21), 0.08);
	d = blend(d, get_tongue(q, vec3(-0.50, -0.02, 0.0), vec3(-0.78, 0.18, 0.0), vec3(-0.72, 0.56, 0.0), 0.14), 0.06);
	d = blend(d, get_tongue(q, vec3(0.50, -0.02, 0.0), vec3(0.80, 0.16, 0.0), vec3(0.76, 0.58, 0.0), 0.14), 0.06);
	return (d + 0.028 * sin(f.y * 13.0 + f.x * 9.0 + 5.0 * cloud(f * 3.0)) * smoothstep(0.0, 0.5, f.y)) * 0.65;
}

vec2 map(vec3 p) {
	vec3 f = p - CORE;
	float rock = (ball(f - vec3(0.0, -0.02, 0.14), 0.36) + 0.060 * (cloud(f * 3.2 + 5.0) - 0.5) * 2.0) * 0.8;
	vec2 found = nearer(vec2(rock, ROCK), vec2(get_flames(f), FLAME));
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.30), 0.70), HALO));
}

float relief(vec3 p, float part) {
	if (part == HALO) {
		return get_metal_relief(p);
	}
	return part == FLAME ? get_flame_relief(p - CORE) : get_ember_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	if (part == FLAME) {
		vec3 f = p - CORE;
		return get_flame(f, n, smoothstep(0.0, 1.0, f.y));
	}
	return get_ember(p, n, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
