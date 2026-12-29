shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.02, 0.0, 0.98);
const float FALLOFF = 0.0;
const float WOOD = 1.0;
const float CLOTH = 2.0;
const float BRASS = 3.0;

vec3 to_banner(vec3 p) {
	return turn_z(p - vec3(-0.36, 0.0, 0.0), 0.08);
}

float get_wave(vec3 b) {
	return 0.10 * sin(b.x * 5.5 + b.y * 1.6) * smoothstep(0.0, 0.4, b.x);
}

float get_chevron(vec2 c) {
	return max(abs(c.y + abs(c.x) * 0.85) - 0.060, abs(c.x) - 0.20) * 0.75;
}

float get_flag(vec3 b) {
	float reach = 1.02 - 0.26 * smoothstep(0.24, 0.0, abs(b.y - 0.36)) + 0.05 * grain(vec3(b.y * 16.0, 1.0, 2.0));
	return max(max(-b.x, b.x - reach), abs(b.y - 0.36) - 0.40 + 0.03 * grain(vec3(b.x * 14.0, sign(b.y - 0.36), 5.0)));
}

vec2 map(vec3 p) {
	vec3 b = to_banner(p);
	vec2 found = vec2((limb(b, vec3(0.0, -1.0, 0.0), vec3(0.0, 0.82, 0.0), 0.046, 0.040) - 0.010 * grain(b * vec3(22.0, 5.0, 22.0))) * 0.9, WOOD);
	float z = b.z - get_wave(b);
	found = nearer(found, vec2(max(get_flag(b), abs(z) - 0.020) * 0.6, CLOTH));
	float brass = max(abs(b.x) * 0.9 + abs(b.z) * 1.4 - 0.085 * clamp((0.99 - b.y) / 0.15, 0.0, 1.0), abs(b.y - 0.88) - 0.11) * 0.7;
	brass = min(brass, egg(b - vec3(0.0, 0.77, 0.0), vec3(0.075, 0.045, 0.075)));
	brass = min(brass, hoop(b - vec3(0.0, -0.04, 0.0), 0.045, 0.026));
	vec2 c = b.xy - vec2(0.40, 0.40);
	brass = min(brass, max(min(get_chevron(c), get_chevron(c + vec2(0.0, 0.19))), abs(z - 0.025) - 0.018) * 0.6);
	return nearer(found, vec2(brass, BRASS));
}

float relief(vec3 p, float part) {
	if (part == CLOTH) {
		return get_cloth_relief(p) * 0.5;
	}
	return part == BRASS ? get_metal_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BRASS) {
		return aged_metal(vec3(0.82, 0.54, 0.18), p, edge);
	}
	if (part == WOOD) {
		return aged_leather(vec3(0.22, 0.120, 0.060), p, edge);
	}
	return get_cloth(vec3(0.40, 0.030, 0.026), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
