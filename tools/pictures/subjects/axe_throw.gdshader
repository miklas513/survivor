shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../axe.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.88);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float WOOD = 2.0;
const float LEATHER = 3.0;
const float WIND = 4.0;

vec3 to_axe(vec3 p) {
	return turn_y(turn_z(p - vec3(-0.06, -0.06, 0.10), 0.72), 0.20);
}

float get_wind(vec3 p) {
	float along = fract((atan(p.y, p.x) - 1.05) / 3.14159);
	float width = 0.085 * sin(along * 3.14159) * smoothstep(0.25, 0.45, along) * smoothstep(0.80, 0.60, along);
	return max(abs(length(p.xy) - 0.80) - width + 0.006, abs(p.z + 0.10) - 0.020) * 0.7;
}

vec2 map(vec3 p) {
	vec3 s = to_axe(p);
	vec3 head = s - vec3(0.0, 0.52, 0.0);
	float steel = min(get_axe_blade(head), get_axe_socket(head));
	vec2 spur = bow(head, vec3(0.0, 0.0, 0.0), vec3(-0.22, 0.06, 0.0), vec3(-0.36, -0.12, 0.0));
	steel = min(steel, spur.x - mix(0.080, 0.006, spur.y));
	steel = min(steel, egg(s - vec3(0.0, -0.86, 0.0), vec3(0.085, 0.070, 0.085)));
	vec2 found = nearer(vec2(steel, STEEL), vec2(get_haft(s, 0.70, -0.82), WOOD));
	found = nearer(found, vec2(get_wrapping(s, -0.36, -0.74), LEATHER));
	return nearer(found, vec2(get_wind(p), WIND));
}

float relief(vec3 p, float part) {
	if (part == WIND) {
		return 0.0;
	}
	return part == LEATHER ? get_leather_relief(p) : get_metal_relief(p) * 1.6;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == STEEL) {
		Look look = aged_metal(vec3(0.46, 0.47, 0.50), p, edge);
		look.color = mix(look.color, vec3(0.88, 0.86, 0.82), get_axe_edge(to_axe(p) - vec3(0.0, 0.52, 0.0)) * 0.8);
		return look;
	}
	if (part == WIND) {
		Look look = matte(vec3(0.15, 0.085, 0.045), 0.6);
		look.glow = vec3(0.13, 0.060, 0.022) * mix(0.4, 1.4, cloud(vec3(length(p.xy) * 30.0, atan(p.y, p.x) * 2.0, 0.0)));
		return look;
	}
	return aged_leather(part == WOOD ? vec3(0.24, 0.125, 0.060) : vec3(0.26, 0.050, 0.030), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
