shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.90);
const float FALLOFF = 0.0;
const float HIDE = 1.0;
const float STRAP = 2.0;

vec3 to_roll(vec3 p) {
	return turn_z(turn_y(p, 0.50), 0.42);
}

vec2 map(vec3 p) {
	vec3 s = to_roll(p);
	float around = atan(s.z, s.y);
	float away = length(s.yz);
	float wave = 0.03 * sin(s.x * 7.0 + around * 2.0);
	float roll = max(away - 0.37 - wave, abs(s.x) - 0.74 - 0.03 * sin(around * 5.0));
	float gap = abs(fract((away - around * 0.016) / 0.10) - 0.5) * 0.10;
	roll = max(roll, -max(0.022 - gap, 0.66 - abs(s.x)));
	vec3 f = turn_x(s, -0.35) - vec3(0.0, -0.35, 0.20);
	float flap = block(f, vec3(0.70 + 0.03 * sin(f.z * 14.0), 0.035, 0.34), 0.03);
	vec2 found = vec2(min(roll, flap) * 0.7, HIDE);
	vec3 q = vec3(abs(s.x) - 0.40, s.yz);
	float strap = max(abs(length(q.yz) - 0.42) - 0.025, abs(q.x) - 0.055);
	return nearer(found, vec2(strap * 0.7, STRAP));
}

float relief(vec3 p, float part) {
	return get_leather_relief(p) * 1.3;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == STRAP) {
		return aged_leather(vec3(0.16, 0.070, 0.035), p, edge);
	}
	Look look = aged_leather(vec3(0.36, 0.145, 0.05), p, edge);
	look.color += edge * vec3(0.16, 0.09, 0.04);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
