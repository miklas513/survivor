shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../skull.gdshaderinc"
#include "../flame.gdshaderinc"
#include "../spirit.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.10, 0.88);
const float FALLOFF = 0.0;
const float BONE = 1.0;
const float EYE = 2.0;
const float SPIRIT = 3.0;

vec3 to_head(vec3 p) {
	return turn_y(turn_x(p - vec3(0.0, -0.20, 0.24), 0.05), -0.22) / 1.18;
}

vec3 to_flames(vec3 p) {
	return (p - vec3(0.0, -0.22, 0.0)) / 1.05;
}

vec2 map(vec3 p) {
	vec2 found = get_haunted_skull(to_head(p), BONE, EYE);
	return nearer(found, vec2(get_spirit_flames(to_flames(p)), SPIRIT));
}

float relief(vec3 p, float part) {
	if (part == BONE) {
		return get_skull_relief(to_head(p));
	}
	return part == SPIRIT ? cloud(p * vec3(11.0, 3.4, 9.0)) * 0.06 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BONE) {
		return get_haunted_bone(to_head(p), edge);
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
