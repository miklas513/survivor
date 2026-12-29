shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../hand.gdshaderinc"

const vec3 FRAME = vec3(-0.03, 0.02, 0.87);
const float FALLOFF = 0.0;
const float LEATHER = 1.0;
const float STEEL = 2.0;
const float STRAP = 3.0;
const float BRASS = 4.0;

vec3 to_glove(vec3 p) {
	return turn_z(turn_y(p - vec3(0.02, 0.02, 0.0), 0.30), 0.14);
}

vec2 map(vec3 p) {
	vec3 g = to_glove(p);
	vec2 found = vec2(get_hand(g), LEATHER);
	for (int i = 1; i < 5; i++) {
		Finger finger = FINGERS[i];
		vec3 a = g - mix(finger.base, get_knuckle(finger), 0.42);
		found = nearer(found, vec2(max(egg(a, vec3(finger.thickness * 0.98, finger.reach * 0.20, finger.thickness * 1.30)), finger.thickness * 0.62 - a.z), STEEL));
	}
	float lame = fract((g.y + 0.30) * 5.2);
	vec3 arch = g - vec3(0.0, 0.0, 0.100 - g.x * g.x * 1.1 - (g.y - 0.1) * (g.y - 0.1) * 0.35);
	float back = block(arch, vec3(0.250 - max(0.05 - g.y, 0.0) * 0.20, 0.250, 0.085 - lame * 0.024), 0.03);
	back = max(back, -g.z + 0.09);
	found = nearer(found, vec2(back * 0.8, STEEL));
	found = nearer(found, vec2(ball(vec3(abs(g.x) - 0.185, g.y - 0.205, g.z - 0.150), 0.020), BRASS));
	found = nearer(found, vec2(get_cuff(g, -0.64, 0.28, 0.018), LEATHER));
	found = nearer(found, vec2(min(get_cuff(g, -0.885, 0.045, 0.034), get_cuff(g, -0.40, 0.034, 0.030)), STEEL));
	found = nearer(found, vec2(get_cuff(g + vec3(0.0, g.x * 0.08, 0.0), -0.63, 0.055, 0.028), STRAP));
	vec3 buckle = g - vec3(0.06, -0.635, 0.262);
	float frame = max(block(buckle, vec3(0.085, 0.080, 0.022), 0.015), -block(buckle, vec3(0.050, 0.046, 0.08), 0.01));
	return nearer(found, vec2(frame, BRASS));
}

float relief(vec3 p, float part) {
	vec3 g = to_glove(p);
	if (part == STEEL || part == BRASS) {
		return get_metal_relief(p);
	}
	float seam = smoothstep(0.007, 0.002, abs(g.x + 0.235 - max(g.y, 0.0) * 0.1)) * 0.008 * step(abs(g.y + 0.1), 0.25);
	return get_leather_relief(g) - seam;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 g = to_glove(p);
	if (part == STEEL) {
		return aged_metal(vec3(0.46, 0.47, 0.50), p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.60, 0.37, 0.14), p, edge);
	}
	if (part == STRAP) {
		return aged_leather(vec3(0.085, 0.045, 0.026), p, edge);
	}
	return aged_leather(g.y < -0.36 ? vec3(0.21, 0.098, 0.040) : vec3(0.36, 0.160, 0.060), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
