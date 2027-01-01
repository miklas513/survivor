shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.92);
const float FALLOFF = 0.0;
const float IRON = 1.0;
const float WOOD = 2.0;
const float STEEL = 3.0;
const float HOT = 4.0;

vec2 map(vec3 p) {
	vec3 s = turn_y(turn_x(p - vec3(0.0, -0.18, 0.0), -0.26), 0.42);
	float top = block(s - vec3(0.08, 0.20, 0.0), vec3(0.48, 0.13, 0.22), 0.02);
	float taper = clamp((-0.38 - s.x) / 0.42, 0.0, 1.0);
	vec3 h = s - vec3(-0.58, 0.25 + 0.02 * taper, 0.0);
	float horn = max(length(h.yz) - mix(0.17, 0.02, taper), abs(h.x) - 0.24);
	float waist = block(s - vec3(0.05, -0.08, 0.0), vec3(0.20 + 0.5 * s.y * s.y, 0.20, 0.15), 0.02);
	float foot = block(s - vec3(0.05, -0.30, 0.0), vec3(0.40, 0.085, 0.25), 0.02);
	vec2 found = vec2(min(blend(top, horn * 0.7, 0.05), blend(waist * 0.8, foot, 0.08)), IRON);
	float stump = length(s.xz - vec2(0.05, 0.0)) - 0.46 - 0.012 * sin(atan(s.z, s.x) * 13.0);
	found = nearer(found, vec2(max(stump, abs(s.y + 0.56) - 0.18) * 0.8, WOOD));
	found = nearer(found, vec2(block(s - vec3(0.02, 0.365, 0.04), vec3(0.36, 0.035, 0.07), 0.015), HOT));
	vec3 q = turn_z(p - vec3(0.20, 0.42, 0.26), -0.95);
	found = nearer(found, vec2(limb(q, vec3(0.0, -0.10, 0.0), vec3(0.0, 0.70, 0.0), 0.045, 0.055), WOOD));
	return nearer(found, vec2(block(q - vec3(0.0, -0.10, 0.0), vec3(0.24, 0.12, 0.12), 0.025), STEEL));
}

float relief(vec3 p, float part) {
	return part == WOOD ? grain(p * 24.0) * 0.012 : part == HOT ? 0.0 : get_metal_relief(p) * 1.4;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == WOOD) {
		return matte(vec3(0.44, 0.25, 0.12) * mix(0.5, 1.25, grain(p * 24.0)) + edge * 0.07, 0.85);
	}
	if (part == HOT) {
		Look look = matte(vec3(1.0, 0.35, 0.08), 0.6);
		look.glow += vec3(1.1, 0.32, 0.04);
		return look;
	}
	return aged_metal(part == STEEL ? vec3(0.70, 0.71, 0.74) : vec3(0.42, 0.43, 0.47), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
