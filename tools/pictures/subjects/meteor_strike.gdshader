shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../flame.gdshaderinc"
#include "../ember.gdshaderinc"
#include "../meteor.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.88);
const float FALLOFF = 0.0;
const float ROCK = 1.0;
const float FLAME = 2.0;
const vec3 CORE = vec3(0.24, -0.26, 0.08);

vec3 to_flight(vec3 p) {
	return turn_z(p - CORE, -0.72);
}

vec2 map(vec3 p) {
	vec3 c = (p - CORE - vec3(0.03, -0.03, 0.10)) / 1.22;
	return nearer(vec2(get_boulder(c) * 1.22, ROCK), vec2(get_meteor_tail(to_flight(p)), FLAME));
}

float relief(vec3 p, float part) {
	return part == FLAME ? get_flame_relief(to_flight(p)) : get_ember_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == FLAME) {
		vec3 f = to_flight(p);
		return get_flame(f, n, smoothstep(0.1, 1.2, f.y));
	}
	Look look = get_ember(p, n, edge);
	look.color = vec3(0.13, 0.085, 0.070) * mix(0.4, 1.4, cloud(p * 8.0));
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
