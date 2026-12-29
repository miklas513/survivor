shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, -0.02, 0.90);
const float FALLOFF = 0.0;
const float WOOD = 1.0;
const float IRON = 2.0;
const float GOLD = 3.0;
const float DARK = 4.0;

vec3 to_chest(vec3 p) {
	return turn_y(turn_x(p, -0.34), 0.42);
}

float get_body(vec3 c, float extra) {
	float base = block(c - vec3(0.0, -0.32, 0.0), vec3(0.68, 0.32, 0.42) + extra, 0.02);
	float lid = max(length(vec2(c.z, (c.y - 0.02) * 1.08)) - 0.42 - extra, max(abs(c.x) - 0.68 - extra, -c.y + 0.02));
	return min(base, lid);
}

vec2 map(vec3 p) {
	vec3 c = to_chest(p);
	float groove = 0.012 * smoothstep(0.10, 0.02, abs(fract(c.y * 5.5) - 0.5) * 0.5) * step(c.y, 0.0);
	vec2 found = vec2(get_body(c, 0.0) + groove, WOOD);
	float q = abs(c.x);
	float bands = min(abs(q - 0.40) - 0.075, abs(q - 0.655) - 0.050);
	bands = min(bands, min(abs(c.y + 0.01) - 0.045, abs(c.y + 0.60) - 0.045));
	found = nearer(found, vec2(max(get_body(c, 0.030), bands) * 0.85, IRON));
	vec3 front = vec3(q, c.y, c.z);
	float studs = min(ball(front - vec3(0.40, -0.18, 0.455), 0.034), ball(front - vec3(0.40, -0.44, 0.455), 0.034));
	found = nearer(found, vec2(studs, GOLD));
	vec3 k = c - vec3(0.0, -0.07, 0.47);
	found = nearer(found, vec2(block(k, vec3(0.135, 0.165, 0.045), 0.03), GOLD));
	float hole = min(length(k.xy - vec2(0.0, 0.03)) - 0.036, max(abs(k.x) - 0.018, abs(k.y + 0.03) - 0.055));
	return nearer(found, vec2(max(hole, abs(k.z - 0.045) - 0.008), DARK));
}

float relief(vec3 p, float part) {
	return part == WOOD ? grain(to_chest(p) * vec3(5.0, 34.0, 34.0)) * 0.012 : get_metal_relief(p) * 1.5;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == WOOD) {
		vec3 c = to_chest(p);
		return aged_leather(vec3(0.27, 0.135, 0.058) * mix(0.6, 1.2, grain(c * vec3(4.0, 40.0, 40.0))), p, edge);
	}
	if (part == DARK) {
		return matte(vec3(0.004), 0.9);
	}
	return aged_metal(part == GOLD ? vec3(0.95, 0.60, 0.18) : vec3(0.58, 0.40, 0.19), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
