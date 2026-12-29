shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../boot.gdshaderinc"

const vec3 FRAME = vec3(0.10, 0.02, 0.80);
const float FALLOFF = 0.0;
const float IRON = 1.0;
const float SOLE = 2.0;
const float BRASS = 3.0;
const float FLAME = 4.0;
const float HOLLOW = 5.0;
const float SPIKE = 6.0;

vec3 to_boot(vec3 p) {
	return turn_y(p - vec3(-0.06, 0.08, 0.0), 0.28);
}

float get_lames(vec3 b) {
	float along = b.y < -0.42 ? b.x * 6.5 : b.y * 6.2;
	return fract(along);
}

float get_flames(vec3 b) {
	float d = 10.0;
	for (int i = 0; i < 4; i++) {
		float at = float(i);
		vec3 foot = vec3(-0.40 + at * 0.13, -0.74, 0.02 + 0.10 * at - 0.03 * at * at);
		float height = 0.62 - at * 0.13 + 0.10 * hash11(at + 3.0);
		vec2 tongue = bow(b, foot, foot + vec3(0.11 * sin(at * 1.9), height * 0.5, 0.02), foot + vec3(-0.10 - 0.05 * hash11(at), height, 0.0));
		d = blend(d, tongue.x - 0.100 * pow(1.0 - tongue.y, 0.6) - 0.003, 0.09);
	}
	return max(d, -b.y - 0.80);
}

vec2 map(vec3 p) {
	vec3 b = to_boot(p);
	float iron = get_boot(b) + 0.022 * get_lames(b);
	vec2 found = vec2(max(iron, -limb(b, vec3(-0.10, 0.42, 0.0), vec3(-0.10, 0.80, 0.0), 0.16, 0.17)), IRON);
	found = nearer(found, vec2(get_sole(b), SOLE));
	found = nearer(found, vec2(get_boot_band(b, 0.52, 0.050, 0.045), BRASS));
	vec3 q = vec3(b.x, b.y, b.z);
	vec2 horn = bow(q, vec3(0.08, 0.34, 0.12), vec3(0.34, 0.34, 0.16), vec3(0.32, 0.66, 0.14));
	float spikes = horn.x - mix(0.070, 0.005, horn.y);
	horn = bow(q, vec3(-0.24, -0.46, 0.0), vec3(-0.46, -0.42, 0.0), vec3(-0.50, -0.16, 0.0));
	spikes = min(spikes, horn.x - mix(0.070, 0.005, horn.y));
	horn = bow(q, vec3(0.48, -0.58, 0.0), vec3(0.72, -0.60, 0.0), vec3(0.70, -0.38, 0.0));
	spikes = min(spikes, horn.x - mix(0.080, 0.005, horn.y));
	found = nearer(found, vec2(spikes, SPIKE));
	return nearer(found, vec2(get_flames(b) * 0.8, FLAME));
}

float get_crack(vec3 p) {
	return smoothstep(0.022, 0.004, abs(cloud(p * 3.6 + 2.0) - 0.5));
}

float relief(vec3 p, float part) {
	if (part == FLAME) {
		return cloud(p * vec3(12.0, 5.0, 12.0)) * 0.03;
	}
	return get_metal_relief(p) * 1.8 + (part == IRON ? get_crack(to_boot(p)) * 0.012 : 0.0);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 b = to_boot(p);
	if (part == FLAME) {
		float up = clamp((b.y + 0.82) / 0.50, 0.0, 1.0);
		float heart = pow(max(n.z, 0.0), 1.6);
		vec3 fire = mix(vec3(0.62, 0.030, 0.002), vec3(1.7, 0.36, 0.02), heart * (1.0 - up * 0.75));
		Look look = matte(vec3(0.0), 1.0);
		look.glow = fire * mix(0.7, 1.2, cloud(p * vec3(9.0, 4.0, 9.0)));
		return look;
	}
	float heat = smoothstep(0.45, -0.75, b.y);
	Look look = aged_metal(vec3(0.25, 0.185, 0.175), p, edge);
	if (part == BRASS) {
		look = aged_metal(vec3(0.62, 0.36, 0.13), p, edge);
	}
	if (part == SPIKE) {
		look = get_bone(p, edge);
		look.color *= vec3(0.55, 0.42, 0.36);
	}
	if (part == IRON) {
		look.glow = vec3(1.7, 0.26, 0.015) * get_crack(b) * mix(0.35, 1.1, heat);
		look.glow += vec3(0.9, 0.16, 0.01) * smoothstep(0.90, 1.0, get_lames(b)) * heat;
	}
	look.glow += look.color * vec3(1.6, 0.45, 0.08) * smoothstep(-0.25, -0.80, b.y) * 0.8;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
