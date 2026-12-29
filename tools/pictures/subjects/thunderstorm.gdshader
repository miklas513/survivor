shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../lightning.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float CLOUD = 1.0;
const float BOLT = 2.0;
const float HALO = 3.0;

float get_clouds(vec3 p) {
	vec3 q = mirror(p - vec3(0.0, 0.46, 0.0));
	float d = egg(p - vec3(0.0, 0.58, 0.02), vec3(0.40, 0.28, 0.28));
	d = blend(d, ball(q - vec3(0.36, 0.02, 0.02), 0.25), 0.10);
	d = blend(d, ball(q - vec3(0.64, -0.08, 0.0), 0.19), 0.10);
	d = blend(d, egg(q - vec3(0.20, -0.10, 0.10), vec3(0.42, 0.13, 0.20)), 0.10);
	return (d - 0.10 * (cloud(p * 3.6) - 0.45)) * 0.6;
}

float get_bolts(vec3 p) {
	vec3 b = p - vec3(0.02, 0.0, 0.20);
	float d = get_segment(b, vec2(0.10, 0.36), vec2(-0.16, -0.06), 0.130, 0.150);
	d = min(d, get_segment(b, vec2(-0.16, -0.06), vec2(0.17, -0.10), 0.150, 0.120));
	d = min(d, get_segment(b, vec2(0.17, -0.10), vec2(-0.10, -0.52), 0.120, 0.080));
	d = min(d, get_segment(b, vec2(-0.10, -0.52), vec2(0.07, -0.55), 0.080, 0.070));
	d = min(d, get_segment(b, vec2(0.07, -0.55), vec2(-0.12, -1.00), 0.070, 0.004));
	d = min(d, get_segment(b, vec2(-0.50, 0.26), vec2(-0.64, -0.08), 0.060, 0.060));
	d = min(d, get_segment(b, vec2(-0.64, -0.08), vec2(-0.50, -0.12), 0.060, 0.050));
	d = min(d, get_segment(b, vec2(-0.50, -0.12), vec2(-0.68, -0.56), 0.050, 0.003));
	d = min(d, get_segment(b, vec2(0.56, 0.26), vec2(0.44, -0.04), 0.060, 0.060));
	d = min(d, get_segment(b, vec2(0.44, -0.04), vec2(0.60, -0.08), 0.060, 0.050));
	return min(d, get_segment(b, vec2(0.60, -0.08), vec2(0.48, -0.54), 0.050, 0.003)) * 0.72;
}

vec2 map(vec3 p) {
	vec2 found = nearer(vec2(get_clouds(p), CLOUD), vec2(get_bolts(p), BOLT));
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.24), 0.70), HALO));
}

float relief(vec3 p, float part) {
	if (part == HALO) {
		return get_metal_relief(p);
	}
	return part == CLOUD ? cloud(p * 6.0) * 0.05 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	if (part == BOLT) {
		return get_lightning(vec3(0.80, 0.24, 0.01), vec3(1.6, 0.80, 0.09), vec3(0.8, 0.9, 0.5), get_bolts(vec3(p.xy, 0.20)));
	}
	Look look = matte(vec3(0.050, 0.056, 0.080) * mix(0.4, 1.6, cloud(p * 4.0)), 0.95);
	look.fuzz = 0.4;
	look.glow = vec3(0.40, 0.15, 0.015) * exp(-max(get_bolts(vec3(p.xy, 0.20)), 0.0) * 9.0) * 0.8;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
