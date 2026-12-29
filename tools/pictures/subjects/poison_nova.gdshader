shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../fumes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.90);
const float FALLOFF = 0.0;
const float GLASS = 1.0;
const float CORK = 2.0;
const float FUME = 3.0;
const float BRASS = 4.0;
const vec3 BELLY = vec3(0.0, -0.20, 0.10);

vec3 to_flask(vec3 p) {
	return turn_z(p - BELLY, 0.14);
}

vec2 map(vec3 p) {
	vec3 f = to_flask(p);
	float glass = ball(f, 0.42);
	glass = blend(glass, limb(f, vec3(0.0, 0.30, 0.0), vec3(0.0, 0.70, 0.0), 0.130, 0.105), 0.14);
	glass = max(glass, f.y - 0.74);
	vec2 found = vec2(glass, GLASS);
	float brass = hoop(f - vec3(0.0, 0.73, 0.0), 0.125, 0.038);
	brass = min(brass, hoop(f - vec3(0.0, 0.46, 0.0), 0.135, 0.026));
	found = nearer(found, vec2(brass, BRASS));
	found = nearer(found, vec2(max(length(f.xz) - 0.095 - 0.03 * (f.y - 0.7), abs(f.y - 0.80) - 0.10), CORK));
	return nearer(found, vec2(get_fumes(p), FUME));
}

float relief(vec3 p, float part) {
	if (part == CORK) {
		return cloud(p * 16.0) * 0.02;
	}
	return part == BRASS ? get_metal_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 f = to_flask(p);
	if (part == BRASS) {
		return aged_metal(vec3(0.66, 0.44, 0.18), p, edge);
	}
	if (part == CORK) {
		return matte(vec3(0.34, 0.20, 0.10) * mix(0.5, 1.3, cloud(p * 9.0)), 0.8);
	}
	if (part == FUME) {
		return get_fume_look(vec3(0.17, 0.32, 0.030), p, n);
	}
	Look look = matte(vec3(0.05, 0.08, 0.05), 0.07);
	look.gem = 0.6;
	float level = p.y + 0.10 + 0.020 * sin(p.x * 13.0);
	float bubble = smoothstep(0.62, 0.72, grain(p * 13.0));
	vec3 brew = mix(vec3(0.10, 0.34, 0.010), vec3(0.62, 1.15, 0.05), clamp(0.10 + pow(max(n.z, 0.0), 2.0) * 0.55 * cloud(p * 5.0) * 1.8 + bubble * 0.5, 0.0, 1.0));
	look.glow = brew * smoothstep(0.012, -0.012, level) + vec3(0.5, 0.9, 0.1) * smoothstep(0.030, 0.0, abs(level)) * 0.6;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
