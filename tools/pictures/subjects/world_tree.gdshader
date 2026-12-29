shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../orb.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float ORB = 1.0;
const float CROWN = 2.0;
const float BARK = 3.0;
const float HALO = 4.0;
const vec3 HEART = vec3(0.0, 0.05, 0.28);

float get_branch(vec3 p, vec3 a, vec3 b, vec3 c, float thick, float thin) {
	vec2 branch = bow(p, a, b, c);
	return branch.x - mix(thick, thin, branch.y);
}

vec2 map(vec3 p) {
	vec3 q = mirror(p);
	float bark = get_branch(q, vec3(0.05, -0.62, 0.10), vec3(0.18, -0.18, 0.12), vec3(0.40, 0.30, 0.05), 0.135, 0.055);
	bark = blend(bark, get_branch(q, vec3(0.10, -0.55, 0.10), vec3(0.30, -0.74, 0.18), vec3(0.62, -0.84, 0.10), 0.115, 0.012), 0.06);
	bark = blend(bark, get_branch(q, vec3(0.06, -0.55, 0.18), vec3(0.10, -0.80, 0.30), vec3(0.24, -0.94, 0.26), 0.100, 0.012), 0.06);
	bark = min(bark, get_branch(q, vec3(0.24, 0.02, 0.10), vec3(0.50, 0.02, 0.12), vec3(0.74, 0.20, 0.05), 0.055, 0.010));
	bark = blend(bark, limb(p, vec3(0.0, -0.66, 0.08), vec3(0.0, -0.20, 0.08), 0.21, 0.13), 0.08);
	vec2 found = vec2(bark * 0.8, BARK);
	float crown = egg(p - vec3(0.0, 0.62, 0.0), vec3(0.36, 0.30, 0.28));
	crown = blend(crown, egg(q - vec3(0.40, 0.46, 0.05), vec3(0.32, 0.26, 0.27)), 0.03);
	crown = blend(crown, egg(q - vec3(0.66, 0.20, 0.03), vec3(0.24, 0.19, 0.22)), 0.03);
	crown = blend(crown, egg(p - vec3(0.0, 0.42, 0.12), vec3(0.26, 0.17, 0.24)), 0.03);
	crown -= 0.13 * (cloud(p * 5.5) - 0.42);
	found = nearer(found, vec2(crown * 0.55, CROWN));
	found = nearer(found, vec2(ball(p - HEART, 0.215), ORB));
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.24), 0.70), HALO));
}

float relief(vec3 p, float part) {
	if (part == CROWN) {
		return grain(p * 34.0) * 0.022 + grain(p * 70.0) * 0.010;
	}
	if (part == BARK) {
		return cloud(p * vec3(18.0, 6.0, 18.0)) * 0.035;
	}
	return part == HALO ? get_metal_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	if (part == ORB) {
		return get_green_orb(p - HEART, n, 1.6);
	}
	Look look = part == BARK ? get_bark(p, edge) : get_leaf_look(vec3(0.030, 0.095, 0.022) * mix(0.5, 1.5, grain(p * 26.0)), p, edge);
	look.glow = vec3(0.12, 0.40, 0.03) * exp(-length(p - HEART) * 4.0) * 1.3;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
