shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../sword.gdshaderinc"
#include "../dagger.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.86);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float GRIP = 2.0;
const float WIND = 3.0;

vec3 to_front(vec3 p) {
	return turn_y(turn_z(p - vec3(-0.10, -0.22, 0.16), 0.7854), 0.30) / 1.08;
}

vec3 to_back(vec3 p) {
	return turn_y(turn_z(p - vec3(-0.26, 0.20, -0.16), 0.7854), -0.30) / 0.88;
}

float get_streak(vec3 p, vec3 from, vec3 to) {
	vec2 line = bow(p, from, mix(from, to, 0.5) + vec3(0.001, 0.0, 0.0), to);
	return line.x - 0.030 * sin(line.y * 3.14159) - 0.002;
}

vec2 map(vec3 p) {
	vec3 a = to_front(p);
	vec3 b = to_back(p);
	vec2 found = vec2(min(get_dagger_steel(a), get_dagger_steel(b) * 0.88), STEEL);
	found = nearer(found, vec2(min(get_grip(a, 0.36), get_grip(b, 0.36) * 0.88), GRIP));
	float wind = get_streak(p, vec3(-0.80, -0.50, 0.0), vec3(-0.28, 0.02, 0.0));
	wind = min(wind, get_streak(p, vec3(-0.34, -0.80, 0.0), vec3(0.22, -0.24, 0.0)));
	return nearer(found, vec2(wind, WIND));
}

float relief(vec3 p, float part) {
	return part == GRIP ? get_leather_relief(p) : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == GRIP) {
		return aged_leather(vec3(0.42, 0.035, 0.035), p, edge);
	}
	Look look = aged_metal(vec3(0.66, 0.67, 0.72), p, edge);
	if (part == WIND) {
		look = matte(vec3(0.36, 0.26, 0.25), 0.6);
		look.glow = vec3(0.16, 0.09, 0.09);
	}
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
