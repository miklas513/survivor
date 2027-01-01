shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.92);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float BARK = 2.0;
const float CUT = 3.0;
const float BRASS = 4.0;

vec2 map(vec3 p) {
	vec3 s = turn_y(p - vec3(0.0, 0.16, 0.0), 0.30);
	float around = atan(s.y, s.x);
	float tooth = fract(around / 6.28319 * 18.0);
	float blade = max(length(s.xy) - 0.60 - 0.10 * tooth, abs(s.z) - 0.035) * 0.6;
	blade = max(blade, 0.09 - length(s.xy));
	vec2 found = vec2(blade, STEEL);
	found = nearer(found, vec2(max(abs(length(s.xy) - 0.17) - 0.07, abs(s.z) - 0.075), BRASS));
	vec3 q = turn_y(p - vec3(0.0, -0.50, 0.10), 0.30);
	float log_away = length(q.yz);
	float trunk = max(log_away - 0.29 - 0.014 * sin(atan(q.z, q.y) * 11.0), abs(q.x) - 0.80);
	trunk = max(trunk, -block(q - vec3(0.0, 0.3, -0.10), vec3(0.62, 0.3, 0.05), 0.0));
	return nearer(found, vec2(trunk * 0.8, abs(q.x) > 0.77 && log_away < 0.25 ? CUT : BARK));
}

float relief(vec3 p, float part) {
	return part == BARK ? grain(p * vec3(6.0, 28.0, 28.0)) * 0.03 : part == STEEL ? get_metal_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == STEEL) {
		return aged_metal(vec3(0.68, 0.70, 0.73), p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.76, 0.48, 0.17), p, edge);
	}
	if (part == CUT) {
		return matte(vec3(0.74, 0.47, 0.21), 0.75);
	}
	return matte(mix(vec3(0.13, 0.07, 0.035), vec3(0.42, 0.24, 0.12), grain(p * vec3(6.0, 28.0, 28.0))) + edge * 0.08, 0.9);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
