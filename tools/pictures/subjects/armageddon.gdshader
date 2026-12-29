shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../flame.gdshaderinc"
#include "../ember.gdshaderinc"
#include "../meteor.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float ROCK = 1.0;
const float FLAME = 2.0;
const float HALO = 3.0;

vec2 get_falling(vec3 p, vec3 at, float size) {
	vec3 c = (p - at) / size;
	vec2 found = vec2(get_boulder(c - vec3(0.03, -0.03, 0.10)), ROCK);
	found = nearer(found, vec2(get_meteor_tail(turn_z(c, -0.62)), FLAME));
	return vec2(found.x * size, found.y);
}

vec2 map(vec3 p) {
	vec2 found = get_falling(p, vec3(0.12, -0.24, 0.16), 0.90);
	found = nearer(found, get_falling(p, vec3(0.62, 0.22, -0.02), 0.44));
	found = nearer(found, get_falling(p, vec3(-0.52, -0.52, -0.02), 0.44));
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.26), 0.70), HALO));
}

float relief(vec3 p, float part) {
	if (part == HALO) {
		return get_metal_relief(p);
	}
	return part == FLAME ? get_flame_relief(turn_z(p, -0.62)) : get_ember_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	if (part == FLAME) {
		vec3 f = turn_z(p - vec3(0.12, -0.24, 0.0), -0.62);
		return get_flame(f, n, smoothstep(0.1, 1.2, f.y) * 0.8);
	}
	Look look = get_ember(p * 1.1, n, edge);
	look.color = vec3(0.12, 0.075, 0.060) * mix(0.4, 1.4, cloud(p * 8.0));
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
