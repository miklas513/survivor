shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../skull.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.045, 0.455);
const float FALLOFF = 0.0;
const float BONE = 1.0;

vec3 to_head(vec3 p) {
	return turn_y(turn_x(p, 0.06), -0.20);
}

vec2 map(vec3 p) {
	vec3 h = to_head(p) * vec3(0.93, 1.0, 1.0);
	return vec2(max(get_skull(h), -h.y - 0.385) * 0.85, BONE);
}

float relief(vec3 p, float part) {
	return get_skull_relief(to_head(p));
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	Look look = get_bone(to_head(p), edge);
	float hollow = smoothstep(0.040, -0.010, min(egg(mirror(to_head(p)) - vec3(0.138, -0.002, 0.330), vec3(0.090, 0.078, 0.15)), limb(mirror(to_head(p)), vec3(0.010, -0.090, 0.40), vec3(0.030, -0.165, 0.40), 0.012, 0.024)));
	look.color = (look.color * 1.15 + 0.04) * mix(1.0, 0.04, hollow);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
