shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.95);
const float FALLOFF = 0.0;
const float WOOD = 1.0;
const float STRING = 2.0;
const float STEEL = 3.0;
const float FEATHER = 4.0;
const float GRIP = 5.0;

vec2 map(vec3 p) {
	vec3 s = turn_z(p, -0.72);
	vec2 limbs = bow(s, vec3(-0.34, 0.92, 0.0), vec3(0.72, 0.0, 0.0), vec3(-0.34, -0.92, 0.0));
	float middle = 1.0 - abs(limbs.y * 2.0 - 1.0);
	vec2 found = vec2((limbs.x - mix(0.042, 0.095, smoothstep(0.0, 0.7, middle))) * 0.85, WOOD);
	found = nearer(found, vec2((limbs.x - 0.112) * 0.85 + 0.6 * smoothstep(0.80, 0.78, middle), GRIP));
	found = nearer(found, vec2(limb(s, vec3(-0.34, 0.90, 0.0), vec3(-0.34, -0.90, 0.0), 0.018, 0.018), STRING));
	vec3 a = s - vec3(0.0, 0.0, 0.15);
	found = nearer(found, vec2(limb(a, vec3(-0.52, 0.0, 0.0), vec3(0.74, 0.0, 0.0), 0.042, 0.042), WOOD));
	float tip = max(abs(a.z) - 0.040, abs(a.y) - 0.15 * (1.0 - (a.x - 0.70) / 0.27));
	found = nearer(found, vec2(max(tip, 0.70 - a.x) * 0.7, STEEL));
	float feather = max(max(abs(a.y) - 0.15, abs(a.z) - 0.014), abs(a.x + 0.42 + abs(a.y) * 0.8) - 0.14);
	return nearer(found, vec2(feather * 0.7, FEATHER));
}

float relief(vec3 p, float part) {
	return part == STEEL ? get_metal_relief(p) : part == GRIP ? get_leather_relief(p) : grain(p * 26.0) * 0.008;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == STEEL) {
		return aged_metal(vec3(0.76, 0.78, 0.82), p, edge);
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.04, 0.11, 0.32), p, edge);
	}
	if (part == FEATHER) {
		return matte(vec3(0.05, 0.16, 0.48) * mix(0.6, 1.3, grain(p * 24.0)) + edge * 0.08, 0.8);
	}
	if (part == STRING) {
		return matte(vec3(0.80, 0.74, 0.60), 0.8);
	}
	return matte(vec3(0.48, 0.26, 0.10) * mix(0.55, 1.25, grain(p * 24.0)) + edge * 0.10, 0.7);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
