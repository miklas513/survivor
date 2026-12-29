shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(-0.07, -0.09, 0.83);
const float FALLOFF = 0.0;
const float BLADE = 1.0;
const float SILVER = 2.0;
const float GRIP = 3.0;
const float GEM = 4.0;
const float RUNE = 5.0;

vec3 to_sword(vec3 p) {
	return turn_y(turn_z(p - vec3(-0.40, -0.40, 0.0), 0.7854), 0.14);
}

float get_blade_width(vec3 s) {
	float up = clamp(s.y / 1.34, 0.0, 1.0);
	float barbs = fract(s.y * 4.2 + 0.1);
	return (0.170 + 0.080 * sin(up * 3.1) - barbs * 0.062) * (1.0 - pow(up, 4.0));
}

vec2 map(vec3 p) {
	vec3 s = to_sword(p);
	float width = get_blade_width(s);
	float blade = max(abs(s.x) * 0.26 + abs(s.z) - width * 0.26, max(-s.y, s.y - 1.34));
	float rune = max(abs(s.x + 0.012 * sin(s.y * 21.0)) - 0.014, abs(s.y - 0.52) - 0.40);
	vec2 found = vec2(blade * 0.8, rune < 0.0 ? RUNE : BLADE);
	vec2 moon = bow(s, vec3(-0.36, 0.30, 0.0), vec3(0.0, -0.26, 0.0), vec3(0.36, 0.30, 0.0));
	found = nearer(found, vec2(moon.x - mix(0.070, 0.006, pow(abs(moon.y - 0.5) * 2.0, 1.6)), SILVER));
	found = nearer(found, vec2(jewel(s - vec3(0.0, 0.03, 0.075), vec3(0.080, 0.105, 0.06)), GEM));
	float twist = 0.008 * sin(s.y * 75.0 + atan(s.x, s.z));
	found = nearer(found, vec2((limb(s, vec3(0.0, -0.06, 0.0), vec3(0.0, -0.40, 0.0), 0.048, 0.052) - twist) * 0.8, GRIP));
	vec2 hook = bow(s, vec3(0.0, -0.42, 0.0), vec3(0.16, -0.50, 0.0), vec3(0.06, -0.62, 0.0));
	found = nearer(found, vec2(hook.x - mix(0.055, 0.008, hook.y), SILVER));
	return nearer(found, vec2(ball(s - vec3(0.0, -0.44, 0.0), 0.070), SILVER));
}

float relief(vec3 p, float part) {
	if (part == GRIP) {
		return get_leather_relief(p);
	}
	return part == GEM || part == RUNE ? 0.0 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_sword(p);
	if (part == RUNE) {
		Look look = matte(vec3(0.20, 0.08, 0.45), 0.3);
		look.glow = vec3(0.42, 0.15, 1.25);
		return look;
	}
	if (part == GEM) {
		return get_gem(vec3(0.38, 0.12, 0.95), p, n, 1.0);
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.040, 0.026, 0.050), p, edge);
	}
	if (part == SILVER) {
		return aged_metal(vec3(0.52, 0.50, 0.60), p, edge);
	}
	Look look = metal(vec3(0.070, 0.050, 0.135) * mix(0.6, 1.3, cloud(p * 8.0)), 0.52);
	float rim = smoothstep(0.036, 0.004, get_blade_width(s) - abs(s.x));
	look.glow = vec3(0.24, 0.09, 0.85) * rim * 0.85;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
