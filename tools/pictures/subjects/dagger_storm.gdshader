shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../sword.gdshaderinc"
#include "../dagger.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float GRIP = 2.0;
const float HALO = 3.0;
const vec3 HUB = vec3(0.0, -0.62, 0.10);

vec3 to_dagger(vec3 p) {
	vec3 f = p - HUB;
	float turn = clamp(floor(atan(f.x, f.y) / 0.44 + 0.5), -2.0, 2.0);
	vec3 s = turn_z(f, turn * 0.44) - vec3(0.0, 0.50, 0.05 * (2.0 - abs(turn)));
	return s / mix(1.06, 0.92, abs(turn) * 0.5);
}

vec2 map(vec3 p) {
	vec3 s = to_dagger(p);
	vec2 found = vec2(get_dagger_steel(s) * 0.7, STEEL);
	found = nearer(found, vec2(get_grip(s, 0.36) * 0.7, GRIP));
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.24), 0.70), HALO));
}

float relief(vec3 p, float part) {
	return part == GRIP ? get_leather_relief(p) : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == GRIP) {
		return aged_leather(vec3(0.42, 0.030, 0.030), p, edge);
	}
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	vec3 s = to_dagger(p);
	Look look = aged_metal(vec3(0.70, 0.69, 0.72), p, edge);
	float rune = smoothstep(0.016, 0.006, abs(s.x)) * smoothstep(0.08, 0.14, s.y) * smoothstep(0.76, 0.60, s.y);
	look.glow = vec3(1.7, 0.10, 0.06) * rune;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
