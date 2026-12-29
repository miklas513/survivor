shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, -0.235, 0.74);
const float FALLOFF = 0.0;
const float BRASS = 1.0;
const float GEM = 2.0;
const float DARK = 3.0;

float get_chain(vec3 p) {
	vec3 q = mirror(p);
	vec2 path = bow(q, vec3(0.035, 0.12, 0.02), vec3(0.34, 0.26, 0.02), vec3(0.56, 0.86, -0.06));
	float link = path.y * 13.0;
	float open = abs(fract(link) - 0.5);
	float beads = path.x - 0.030 - 0.026 * sqrt(max(1.0 - open * open * 4.0, 0.0));
	return beads * 0.7;
}

vec2 map(vec3 p) {
	vec2 found = vec2(get_chain(p), BRASS);
	vec3 g = turn_y(p - vec3(0.0, -0.38, 0.05), 0.22);
	vec3 q = mirror(g);
	float ring = length(g.xy * vec2(1.0, 0.86));
	float plate = max(ring - 0.36, abs(g.z) - 0.045 + 0.02 * smoothstep(0.30, 0.36, ring));
	found = nearer(found, vec2(plate, BRASS));
	float ropes = length(vec2(ring - 0.335, g.z - 0.045)) - 0.034 - 0.009 * sin(atan(g.x, g.y) * 34.0 + g.z * 20.0);
	found = nearer(found, vec2(ropes * 0.8, BRASS));
	found = nearer(found, vec2(length(vec2(ring - 0.225, g.z - 0.060)) - 0.030, BRASS));
	found = nearer(found, vec2(egg(g - vec3(0.0, 0.0, 0.04), vec3(0.205, 0.235, 0.135)), GEM));
	float turn = atan(g.x, g.y * 0.86);
	float slot = (floor(turn / TAU * 8.0) + 0.5) / 8.0 * TAU;
	vec3 stud = g - vec3(sin(slot) * 0.278, cos(slot) * 0.278 / 0.86, 0.055);
	found = nearer(found, vec2(ball(stud, 0.030), DARK));
	found = nearer(found, vec2(limb(q, vec3(0.0, 0.40, 0.0), vec3(0.0, 0.50, 0.0), 0.070, 0.050), BRASS));
	float drop = jewel(g - vec3(0.0, -0.475, 0.0), vec3(0.060, 0.090, 0.055));
	return nearer(found, vec2(drop, GEM));
}

float relief(vec3 p, float part) {
	return part == GEM ? 0.0 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == GEM) {
		Look look = get_gem(vec3(0.05, 0.50, 0.68), p, n, 0.85);
		return look;
	}
	if (part == DARK) {
		return aged_metal(vec3(0.66, 0.66, 0.68), p, edge);
	}
	return aged_metal(vec3(0.70, 0.46, 0.19), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
