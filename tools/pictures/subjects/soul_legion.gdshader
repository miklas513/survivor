shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../skull.gdshaderinc"
#include "../flame.gdshaderinc"
#include "../spirit.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float BONE = 1.0;
const float EYE = 2.0;
const float SPIRIT = 3.0;
const float HALO = 4.0;

vec3 to_ghost(vec3 p) {
	if (abs(p.x) < 0.30 + 0.10 * p.y) {
		return (p - vec3(0.0, -0.16, 0.26)) / 1.0;
	}
	return (p - vec3(0.60 * sign(p.x), -0.30, 0.04)) / 0.64;
}

vec3 to_head(vec3 p) {
	vec3 g = to_ghost(p);
	return turn_y(turn_x(g, 0.05), p.x < -0.30 ? 0.35 : (p.x > 0.30 ? -0.35 : 0.0));
}

vec3 to_flames(vec3 p) {
	return to_ghost(p) - vec3(0.0, 0.0, -0.18);
}

vec2 map(vec3 p) {
	vec2 found = get_haunted_skull(to_head(p), BONE, EYE);
	found = nearer(found, vec2(get_spirit_flames(to_flames(p)) * 0.9, SPIRIT));
	found.x *= 0.60;
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.30), 0.70), HALO));
}

float relief(vec3 p, float part) {
	if (part == BONE) {
		return get_skull_relief(to_head(p));
	}
	if (part == HALO) {
		return get_metal_relief(p);
	}
	return part == SPIRIT ? cloud(p * vec3(11.0, 3.4, 9.0)) * 0.05 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BONE) {
		return get_haunted_bone(to_head(p), edge);
	}
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	if (part == SPIRIT) {
		return get_spirit(to_flames(p), n);
	}
	Look look = matte(vec3(0.0), 0.5);
	look.glow = vec3(0.30, 1.6, 1.05);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
