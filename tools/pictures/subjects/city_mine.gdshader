shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.92);
const float FALLOFF = 0.0;
const float IRON = 1.0;
const float WOOD = 2.0;
const float ROCK = 3.0;
const float ORE = 4.0;

vec3 to_cart(vec3 p) {
	return turn_y(turn_x(p, -0.26), 0.58);
}

vec2 map(vec3 p) {
	vec3 s = to_cart(p);
	float slope = 1.0 + (s.y + 0.1) * 0.28;
	vec3 b = vec3(s.x / slope, s.y + 0.10, s.z / slope);
	float body = block(b, vec3(0.62, 0.30, 0.42), 0.03);
	vec2 found = vec2(body * 0.7, WOOD);
	vec3 a = abs(b);
	float rims = max(block(b - vec3(0.0, 0.27, 0.0), vec3(0.67, 0.055, 0.47), 0.02), -block(b - vec3(0.0, 0.3, 0.0), vec3(0.56, 0.2, 0.36), 0.0));
	rims = min(rims, block(b + vec3(0.0, 0.28, 0.0), vec3(0.66, 0.05, 0.46), 0.02));
	rims = min(rims, block(vec3(a.x - 0.60, b.y, a.z - 0.40), vec3(0.055, 0.30, 0.055), 0.015));
	vec3 w = vec3(abs(s.x) - 0.36, s.y + 0.58, abs(s.z) - 0.42);
	rims = min(rims, max(abs(length(w.xy) - 0.15) - 0.05, abs(w.z) - 0.05));
	rims = min(rims, max(length(w.xy) - 0.05, abs(w.z) - 0.08));
	found = nearer(found, vec2(rims * 0.7, IRON));
	float rock = egg(s - vec3(0.0, 0.20, 0.0), vec3(0.60, 0.34, 0.42)) + 0.16 * (cloud(s * 5.0) - 0.5);
	found = nearer(found, vec2(rock * 0.6, ROCK));
	float ore = jewel(turn_z(s - vec3(-0.22, 0.46, 0.16), 0.5), vec3(0.22));
	ore = min(ore, jewel(turn_z(s - vec3(0.25, 0.43, 0.18), 1.1), vec3(0.20)));
	ore = min(ore, jewel(turn_z(s - vec3(0.02, 0.62, -0.05), 0.2), vec3(0.20)));
	return nearer(found, vec2(ore * 0.8, ORE));
}

float relief(vec3 p, float part) {
	return part == ROCK ? cloud(p * 9.0) * 0.04 : part == WOOD ? grain(to_cart(p) * vec3(5.0, 26.0, 5.0)) * 0.015 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == IRON) {
		return aged_metal(vec3(0.50, 0.48, 0.47), p, edge);
	}
	if (part == ORE) {
		return metal(vec3(0.90, 0.52, 0.26) + edge * 0.2, 0.32);
	}
	if (part == ROCK) {
		return matte(vec3(0.30, 0.30, 0.33) * mix(0.5, 1.3, cloud(p * 6.0)) + edge * 0.1, 0.85);
	}
	return matte(vec3(0.42, 0.23, 0.11) * mix(0.5, 1.3, grain(to_cart(p) * vec3(5.0, 26.0, 5.0))) + edge * 0.08, 0.85);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
