shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.82);
const float FALLOFF = 0.0;
const float SILVER = 1.0;
const float RUBY = 2.0;
const float WING = 3.0;

float get_chain(vec3 p) {
	vec3 q = mirror(p);
	vec2 path = bow(q, vec3(0.13, 0.13, 0.0), vec3(0.36, 0.34, 0.0), vec3(0.40, 0.90, -0.06));
	float open = abs(fract(path.y * 10.0) - 0.5);
	return (path.x - 0.022 - 0.026 * sqrt(max(1.0 - open * open * 4.0, 0.0))) * 0.7;
}

vec2 get_wing(vec3 p) {
	vec3 q = mirror(p) - vec3(0.20, 0.02, -0.02);
	q.z += q.x * 0.22;
	vec2 arm = bow(q, vec3(0.0, 0.0, 0.0), vec3(0.32, 0.44, 0.0), vec3(0.66, 0.16, 0.0));
	float bones = arm.x - mix(0.048, 0.012, arm.y);
	vec3 wrist = vec3(0.31, 0.262, 0.0);
	bones = min(bones, limb(q, wrist, vec3(0.50, -0.22, 0.0), 0.026, 0.008));
	bones = min(bones, limb(q, wrist, vec3(0.26, -0.30, 0.0), 0.026, 0.008));
	bones = min(bones, limb(q, wrist, vec3(0.33, 0.42, 0.0), 0.030, 0.004));
	float sheet = max(-q.x, arm.x - 0.6);
	sheet = max(sheet, q.y - 0.262 * smoothstep(0.0, 0.30, q.x) - 0.02 + max(q.x - 0.31, 0.0) * 0.42);
	sheet = max(sheet, -(length(q.xy - vec2(0.66, -0.16)) - 0.20));
	sheet = max(sheet, -(length(q.xy - vec2(0.385, -0.40)) - 0.175));
	sheet = max(sheet, -(length(q.xy - vec2(0.11, -0.40)) - 0.19));
	sheet = max(sheet, max(q.x - 0.66, -q.y - 0.32));
	sheet = max(sheet, abs(q.z) - 0.012);
	return nearer(vec2(bones, SILVER), vec2(sheet * 0.8, WING));
}

vec2 map(vec3 p) {
	vec2 found = vec2(get_chain(p), SILVER);
	found = nearer(found, get_wing(p));
	vec3 g = p - vec3(0.0, -0.14, 0.08);
	vec3 q = mirror(g);
	vec3 f = vec3(q.x, g.y, abs(g.z));
	float outline = max(f.x * 0.86 + g.y * 0.50, f.x * 0.90 - g.y * 0.42);
	outline = max(outline, max(-g.y * 0.80 - 0.10, g.y * 0.92));
	float cut = max(outline - 0.235, outline * 0.62 + f.z - 0.235);
	cut = max(cut, f.z - 0.150);
	found = nearer(found, vec2(cut * 0.75, RUBY));
	float frame = max(abs(outline - 0.262) - 0.034, abs(g.z) - 0.066);
	found = nearer(found, vec2(frame * 0.75, SILVER));
	vec2 fang = bow(q, vec3(0.215, 0.12, 0.04), vec3(0.20, -0.02, 0.22), vec3(0.085, -0.03, 0.165));
	found = nearer(found, vec2(fang.x - mix(0.042, 0.007, fang.y), SILVER));
	fang = bow(q, vec3(0.10, -0.32, 0.04), vec3(0.08, -0.24, 0.20), vec3(0.030, -0.15, 0.165));
	found = nearer(found, vec2(fang.x - mix(0.038, 0.007, fang.y), SILVER));
	float drop = limb(g, vec3(0.0, -0.56, 0.0), vec3(0.0, -0.46, 0.0), 0.046, 0.006);
	return nearer(found, vec2(drop, RUBY));
}

float relief(vec3 p, float part) {
	if (part == WING) {
		return cloud(p * 16.0) * 0.016;
	}
	return part == RUBY ? 0.0 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == RUBY) {
		Look look = get_gem(vec3(0.80, 0.008, 0.020), p, n, 0.80);
		look.glow += vec3(0.10, 0.001, 0.003) + vec3(0.5, 0.05, 0.05) * edge * 0.4;
		return look;
	}
	if (part == WING) {
		Look look = matte(vec3(0.115, 0.075, 0.095) * mix(0.5, 1.3, cloud(p * 9.0)), 0.5);
		look.skin = 0.5;
		return look;
	}
	return aged_metal(vec3(0.52, 0.52, 0.57), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
