shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../fumes.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float LEATHER = 1.0;
const float BRASS = 2.0;
const float LENS = 3.0;
const float FUME = 4.0;
const float HALO = 5.0;
const float HAT = 6.0;

vec3 to_mask(vec3 p) {
	return turn_y(p - vec3(0.10, 0.02, 0.12), 0.72);
}

float get_beak(vec3 m) {
	vec2 beak = bow(m * vec3(1.0, 0.92, 1.0), vec3(0.0, -0.02, 0.18), vec3(0.0, 0.06, 0.74), vec3(0.0, -0.46, 1.04));
	return beak.x - mix(0.235, 0.020, pow(beak.y, 0.85));
}

vec2 get_mask(vec3 m) {
	float face = blend(egg(m - vec3(0.0, 0.04, 0.0), vec3(0.34, 0.42, 0.36)), get_beak(m), 0.10);
	vec2 found = vec2(face, LEATHER);
	vec3 q = mirror(m);
	vec3 eye = turn_y(q - vec3(0.195, 0.10, 0.285), -0.50);
	found = nearer(found, vec2(max(length(eye.xy) - 0.105, abs(eye.z) - 0.055), LENS));
	found = nearer(found, vec2(length(vec2(length(eye.xy) - 0.118, eye.z - 0.045)) - 0.032, BRASS));
	float hat = max(length(m.xz) - 0.64, abs(m.y - 0.33 + 0.10 * length(m.xz)) - 0.032);
	hat = min(hat, max(length(m.xz) - 0.33 + 0.10 * (m.y - 0.3), max(0.28 - m.y, m.y - 0.74)));
	found = nearer(found, vec2(hat * 0.85, HAT));
	return nearer(found, vec2(max(abs(length(m.xz) - 0.335) - 0.018, abs(m.y - 0.38) - 0.045), BRASS));
}

vec2 map(vec3 p) {
	vec2 found = get_mask(to_mask(p));
	found.x *= 0.85;
	found = nearer(found, vec2(get_fumes(p), FUME));
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.34), 0.70), HALO));
}

float relief(vec3 p, float part) {
	if (part == LEATHER || part == HAT) {
		return get_leather_relief(p) * 1.4;
	}
	return part == BRASS || part == HALO ? get_metal_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.78, 0.50, 0.18), p, edge);
	}
	if (part == LENS) {
		Look look = get_gem(vec3(0.35, 0.95, 0.04), p, n, 1.2);
		look.glow += vec3(0.25, 0.75, 0.03);
		return look;
	}
	if (part == FUME) {
		return get_fume_look(vec3(0.26, 0.045, 0.40), p, n);
	}
	if (part == HAT) {
		return aged_leather(vec3(0.075, 0.050, 0.060), p, edge);
	}
	Look look = aged_leather(vec3(0.27, 0.165, 0.090), p, edge);
	float seam = smoothstep(0.014, 0.005, abs(to_mask(p).x)) * step(0.3, to_mask(p).z);
	look.color *= 1.0 - 0.7 * seam;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
