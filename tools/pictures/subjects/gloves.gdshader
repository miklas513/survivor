shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(-0.03, -0.045, 0.86);
const float FALLOFF = 0.0;
const float LEATHER = 1.0;
const float STEEL = 2.0;
const float STRAP = 3.0;
const float BRASS = 4.0;
const float INSIDE = 5.0;

vec3 to_glove(vec3 p) {
	return turn_z(turn_y(p - vec3(0.05, -0.02, 0.0), 0.30), 0.14);
}

vec2 get_finger(vec3 g, vec3 base, vec3 lean, float reach, float thickness) {
	vec3 way = normalize(lean);
	vec3 middle = base + way * reach * 0.42;
	vec3 upper = middle + normalize(way + vec3(0.0, 0.0, 0.55)) * reach * 0.32;
	vec3 tip = upper + normalize(way + vec3(0.0, 0.0, 1.5)) * reach * 0.24;
	float d = limb(g, base, middle, thickness * 1.02, thickness);
	d = blend(d, limb(g, middle, upper, thickness, thickness * 0.95), 0.02);
	d = blend(d, limb(g, upper, tip, thickness * 0.95, thickness * 0.82), 0.02);
	vec2 found = vec2(d, LEATHER);
	vec3 a = g - mix(base, middle, 0.42);
	float plate = max(egg(a, vec3(thickness * 0.98, reach * 0.20, thickness * 1.30)), thickness * 0.62 - a.z);
	return nearer(found, vec2(plate, STEEL));
}

vec2 map(vec3 p) {
	vec3 g = to_glove(p);
	float palm = block(g - vec3(0.0, 0.02, 0.0), vec3(0.265, 0.27, 0.105), 0.10);
	palm = blend(palm, limb(g, vec3(-0.16, -0.18, 0.02), vec3(-0.30, 0.02, 0.06), 0.13, 0.095), 0.08);
	palm = blend(palm, egg(g - vec3(0.0, -0.36, 0.0), vec3(0.20, 0.20, 0.13)), 0.10);
	vec2 found = vec2(palm, LEATHER);
	vec2 thumb = get_finger(g, vec3(-0.27, -0.03, 0.06), vec3(-0.62, 0.80, 0.05), 0.46, 0.092);
	found.x = blend(found.x, thumb.x, thumb.y == LEATHER ? 0.05 : 0.004);
	found.y = thumb.x < palm && thumb.y == STEEL ? STEEL : LEATHER;
	found = nearer(found, get_finger(g, vec3(-0.205, 0.25, 0.0), vec3(-0.09, 1.0, 0.0), 0.47, 0.086));
	found = nearer(found, get_finger(g, vec3(-0.068, 0.27, 0.0), vec3(-0.03, 1.0, 0.0), 0.54, 0.088));
	found = nearer(found, get_finger(g, vec3(0.070, 0.26, 0.0), vec3(0.06, 1.0, 0.0), 0.50, 0.086));
	found = nearer(found, get_finger(g, vec3(0.200, 0.22, 0.0), vec3(0.13, 1.0, 0.0), 0.40, 0.078));

	float lame = fract((g.y + 0.30) * 5.2);
	vec3 arch = g - vec3(0.0, 0.0, 0.100 - g.x * g.x * 1.1 - (g.y - 0.1) * (g.y - 0.1) * 0.35);
	float back = block(arch, vec3(0.250 - max(0.05 - g.y, 0.0) * 0.20, 0.250, 0.085 - lame * 0.024), 0.03);
	back = max(back, -g.z + 0.09);
	found = nearer(found, vec2(back * 0.8, STEEL));

	vec3 rivet = vec3(abs(g.x) - 0.185, g.y - 0.205, g.z - 0.150);
	found = nearer(found, vec2(ball(rivet, 0.020), BRASS));

	float down = clamp((-g.y - 0.36) / 0.56, 0.0, 1.0);
	float flare = length(g.xz * vec2(1.0, 1.35)) - mix(0.225, 0.43, pow(down, 1.15));
	float cuff = max(abs(flare) - 0.020, abs(g.y + 0.64) - 0.28);
	found = nearer(found, vec2(cuff * 0.75, LEATHER));
	float rim = max(abs(flare - 0.012) - 0.030, abs(g.y + 0.885) - 0.040);
	rim = min(rim, max(abs(flare - 0.012) - 0.026, abs(g.y + 0.40) - 0.032));
	found = nearer(found, vec2(rim * 0.75, STEEL));
	float strap = max(abs(flare - 0.018) - 0.024, abs(g.y + 0.63 + g.x * 0.08) - 0.052);
	found = nearer(found, vec2(strap * 0.75, STRAP));
	vec3 buckle = g - vec3(0.06, -0.635, 0.262);
	float frame = max(block(buckle, vec3(0.085, 0.080, 0.022), 0.015), -block(buckle, vec3(0.050, 0.046, 0.08), 0.01));
	frame = min(frame, limb(buckle, vec3(-0.08, 0.0, 0.02), vec3(0.07, 0.0, 0.03), 0.012, 0.010));
	found = nearer(found, vec2(frame, BRASS));
	return found;
}

float relief(vec3 p, float part) {
	vec3 g = to_glove(p);
	if (part == STEEL || part == BRASS) {
		return cloud(p * 6.0) * 0.006;
	}
	float seam = smoothstep(0.007, 0.002, abs(g.x + 0.235 - max(g.y, 0.0) * 0.1)) * 0.008 * step(abs(g.y + 0.1), 0.25);
	float creases = smoothstep(0.10, 0.0, abs(cloud(vec3(g.x * 3.0, g.y * 8.0, g.z * 3.0)) - 0.48)) * 0.007;
	return grain(p * 85.0) * 0.0022 + cloud(p * 7.0) * 0.012 - creases - seam;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 g = to_glove(p);
	if (part == STEEL) {
		return aged_metal(vec3(0.42, 0.43, 0.45), p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.60, 0.37, 0.14), p, edge);
	}
	if (part == STRAP) {
		return aged_leather(vec3(0.085, 0.045, 0.026), p, edge);
	}
	return aged_leather(g.y < -0.36 ? vec3(0.20, 0.098, 0.042) : vec3(0.36, 0.165, 0.062), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
