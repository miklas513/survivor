shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, -0.02, 0.62);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float BRASS = 2.0;
const float LINING = 3.0;
const float STRAP = 4.0;

vec3 to_helm(vec3 p) {
	return turn_x(turn_y(p - vec3(0.0, -0.03, 0.0), 0.50), -0.08);
}

vec2 map(vec3 p) {
	vec3 h = to_helm(p);
	vec3 q = mirror(h);
	float dome = egg(h - vec3(0.0, 0.02, 0.0), vec3(0.43, 0.52, 0.50));
	dome = blend(dome, limb(h, vec3(0.0, 0.40, 0.0), vec3(0.0, 0.54, 0.0), 0.06, 0.015), 0.10);
	float shell = max(max(dome, -dome - 0.035), -h.y);
	vec2 found = vec2(shell, STEEL);
	float ribs = min(abs(h.x), abs(h.z)) - 0.040;
	found = nearer(found, vec2(max(max(dome - 0.018, -dome), max(ribs, -h.y)), BRASS));
	found = nearer(found, vec2(max(max(dome - 0.030, -dome - 0.02), abs(h.y - 0.050) - 0.062), BRASS));
	float around = atan(h.x, h.z);
	float slot = (floor(around / TAU * 16.0) + 0.5) / 16.0 * TAU;
	vec3 rivet = h - vec3(sin(slot) * 0.455, 0.050, cos(slot) * 0.530);
	found = nearer(found, vec2(ball(rivet, 0.026) * 0.8, STEEL));
	float nasal = block(h - vec3(0.0, -0.135, 0.525), vec3(0.050 + 0.020 * smoothstep(-0.1, -0.3, h.y), 0.185, 0.022), 0.016);
	found = nearer(found, vec2(nasal, STEEL));
	float side = egg(h * vec3(1.0, 0.0, 1.0), vec3(0.42, 1.0, 0.49));
	float cheek = max(abs(side + 0.012) - 0.017, length(vec2((h.z - 0.17) * 1.05, max(abs(h.y + 0.15) - 0.17, 0.0))) - 0.195);
	cheek = max(cheek, 0.10 - q.x);
	found = nearer(found, vec2(cheek * 0.8, STEEL));
	float neck = max(abs(side + 0.012 - max(-h.y, 0.0) * 0.22) - 0.017, max(h.z + 0.09, max(-h.y - 0.33, h.y)));
	float lame = fract(h.y * 9.0) * 0.016;
	found = nearer(found, vec2((neck + lame) * 0.7, STEEL));
	found = nearer(found, vec2(max(side + 0.045, max(-h.y - 0.24, h.y - 0.05)), LINING));
	return found;
}

float relief(vec3 p, float part) {
	return part == LINING ? cloud(p * 14.0) * 0.03 : get_metal_relief(p) * 1.4;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == LINING) {
		return matte(vec3(0.030, 0.018, 0.012), 0.9);
	}
	return aged_metal(part == BRASS ? vec3(0.62, 0.39, 0.155) : vec3(0.56, 0.58, 0.61), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
