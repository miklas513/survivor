shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../axe.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.94);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float WOOD = 2.0;
const float LEATHER = 3.0;
const float IRON = 4.0;

vec3 to_axe(vec3 p) {
	return turn_y(turn_z(p, -0.12), 0.24);
}

vec3 to_head(vec3 p) {
	return (mirror(to_axe(p)) - vec3(0.0, 0.38, 0.0)) / 1.34;
}

vec2 map(vec3 p) {
	vec3 s = to_axe(p);
	vec3 head = to_head(p);
	vec2 found = vec2(get_axe_blade(head) * 1.34, STEEL);
	float iron = get_axe_socket(head) * 1.34;
	iron = min(iron, egg(s - vec3(0.0, -0.94, 0.0), vec3(0.095, 0.080, 0.095)));
	iron = min(iron, hoop(s - vec3(0.0, -0.18, 0.0), 0.060, 0.026));
	found = nearer(found, vec2(iron, IRON));
	found = nearer(found, vec2(get_haft(s, 0.60, -0.90), WOOD));
	return nearer(found, vec2(get_wrapping(s, -0.46, -0.86), LEATHER));
}

float relief(vec3 p, float part) {
	return part == LEATHER ? get_leather_relief(p) : get_metal_relief(p) * 1.6;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == IRON) {
		return aged_metal(vec3(0.36, 0.35, 0.37), p, edge);
	}
	if (part == WOOD || part == LEATHER) {
		return aged_leather(part == WOOD ? vec3(0.20, 0.105, 0.052) : vec3(0.10, 0.055, 0.035), p, edge);
	}
	vec3 head = to_head(p);
	float away = length(head.xy - vec2(0.05, 0.0));
	Look look = aged_metal(vec3(0.50, 0.51, 0.54), p, edge);
	float blood = smoothstep(0.02, -0.02, 0.43 - 0.17 * cloud(vec3(head.y * 9.0, to_axe(p).x > 0.0 ? 2.0 : 7.0, 1.0)) - away + 0.05);
	if (blood > 0.5) {
		look = matte(vec3(0.27, 0.006, 0.008) * mix(0.5, 1.2, cloud(p * 9.0)), 0.18);
		look.glow = vec3(0.07, 0.001, 0.002);
	}
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
