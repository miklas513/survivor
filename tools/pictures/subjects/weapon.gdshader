shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(-0.09, -0.09, 0.79);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float BRASS = 2.0;
const float GRIP = 3.0;

vec3 to_sword(vec3 p) {
	return turn_y(turn_z(p - vec3(-0.40, -0.40, 0.0), 0.7854), 0.16);
}

vec2 map(vec3 p) {
	vec3 s = to_sword(p);
	float up = clamp(s.y / 1.32, 0.0, 1.0);
	float width = 0.185 * mix(1.0, 0.72, up) * (1.0 - pow(up, 9.0));
	float nick = 0.020 * smoothstep(0.035, 0.0, abs(s.y - 0.62)) * step(0.0, s.x) + 0.016 * smoothstep(0.03, 0.0, abs(s.y - 0.90)) * step(s.x, 0.0);
	float blade = max(abs(s.x) * 0.34 + abs(s.z) - (width - nick) * 0.34, max(-s.y, s.y - 1.32));
	blade = max(blade, abs(s.z) - 0.045 + 0.018 * smoothstep(0.034, 0.022, abs(s.x)) * smoothstep(0.95, 0.85, s.y));
	vec2 found = vec2(blade * 0.85, STEEL);
	vec2 guard = bow(s, vec3(-0.33, 0.07, 0.0), vec3(0.0, -0.07, 0.0), vec3(0.33, 0.07, 0.0));
	found = nearer(found, vec2(guard.x - 0.050 - 0.020 * smoothstep(0.32, 0.5, abs(guard.y - 0.5)), BRASS));
	found = nearer(found, vec2(block(s - vec3(0.0, 0.0, 0.0), vec3(0.090, 0.075, 0.075), 0.03), BRASS));
	float twist = 0.008 * sin(s.y * 75.0 + atan(s.x, s.z));
	found = nearer(found, vec2((limb(s, vec3(0.0, -0.06, 0.0), vec3(0.0, -0.40, 0.0), 0.052, 0.056) - twist) * 0.8, GRIP));
	float pommel = blend(egg(s - vec3(0.0, -0.47, 0.0), vec3(0.092, 0.075, 0.070)), ball(s - vec3(0.0, -0.545, 0.0), 0.032), 0.02);
	return nearer(found, vec2(pommel, BRASS));
}

float relief(vec3 p, float part) {
	return part == GRIP ? get_leather_relief(p) : get_metal_relief(p) * 0.8;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == GRIP) {
		return aged_leather(vec3(0.20, 0.090, 0.042), p, edge);
	}
	return aged_metal(part == BRASS ? vec3(0.62, 0.40, 0.16) : vec3(0.68, 0.70, 0.73), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
