shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../axe.gdshaderinc"
#include "../halo.gdshaderinc"
#include "../flame.gdshaderinc"
#include "../ember.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float LEATHER = 2.0;
const float HALO = 3.0;
const vec3 HEAD = vec3(0.0, 0.44, 0.0);

vec3 to_axe(vec3 p) {
	return turn_y(turn_z(p - vec3(-0.04, -0.04, 0.14), 0.62), 0.16);
}

vec2 map(vec3 p) {
	vec3 s = to_axe(p);
	vec3 head = (mirror(s) - HEAD) / 1.32;
	float steel = min(get_axe_blade(head), get_axe_socket(head)) * 1.32;
	steel = min(steel, egg(s - vec3(0.0, -0.98, 0.0), vec3(0.10, 0.09, 0.10)));
	vec2 found = nearer(vec2(steel, STEEL), vec2(get_wrapping(s, 0.40, -0.92), LEATHER));
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.24), 0.70), HALO));
}

float relief(vec3 p, float part) {
	return part == LEATHER ? get_leather_relief(p) : get_metal_relief(p) * 1.6;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == LEATHER) {
		return aged_leather(vec3(0.20, 0.040, 0.026), p, edge);
	}
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	vec3 head = (mirror(to_axe(p)) - HEAD) / 1.32;
	Look look = aged_metal(vec3(0.24, 0.23, 0.25), p, edge);
	look.glow = get_fire(0.42) * get_crack(p * 1.1) * smoothstep(0.06, 0.18, head.x);
	look.glow += get_fire(0.15 + 0.45 * cloud(p * 8.0)) * get_axe_edge(head) * step(abs(head.y), 0.5) * 0.8;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
