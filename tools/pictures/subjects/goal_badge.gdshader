shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.80);
const float FALLOFF = 0.0;
const float IRON = 1.0;
const float PLATE = 2.0;

vec2 map(vec3 p) {
	float away = length(p.xy);
	float around = atan(p.x, p.y);
	float rim = max(abs(away - 0.68) - 0.075, abs(p.z) - 0.060);
	rim = min(rim, length(vec2(away - 0.60, p.z - 0.055)) - 0.020);
	vec3 stud = turn_z(p, floor(around / 0.7854 + 0.5) * 0.7854);
	rim = min(rim, ball(stud - vec3(0.0, 0.69, 0.055), 0.044));
	return nearer(vec2(rim * 0.85, IRON), vec2(max(away - 0.62, abs(p.z + 0.03) - 0.03), PLATE));
}

float relief(vec3 p, float part) {
	return part == IRON ? get_metal_relief(p) * 1.5 : get_leather_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == PLATE) {
		return aged_leather(vec3(0.030, 0.026, 0.026), p, edge);
	}
	Look look = aged_metal(vec3(0.95), p, edge);
	look.color = max(look.color, vec3(0.55));
	look.metal = 0.6;
	look.glow = vec3(0.20);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
