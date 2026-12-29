shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../boot.gdshaderinc"
#include "../wing.gdshaderinc"

const vec3 FRAME = vec3(-0.08, -0.05, 0.86);
const float FALLOFF = 0.0;
const float LEATHER = 1.0;
const float SOLE = 2.0;
const float BRASS = 3.0;
const float FEATHER = 4.0;

vec3 to_boot(vec3 p) {
	return turn_y(turn_z(p - vec3(0.20, 0.06, 0.0), -0.10), 0.22);
}

float get_wing(vec3 b) {
	vec3 w = b - vec3(-0.12, -0.10, 0.27);
	float d = get_feather(w, vec3(0.0, 0.03, 0.02), vec3(-0.84, 0.74, 0.05), 0.120);
	d = min(d, get_feather(w, vec3(0.0, 0.0, 0.05), vec3(-0.86, 0.42, 0.08), 0.115));
	d = min(d, get_feather(w, vec3(0.0, -0.04, 0.08), vec3(-0.76, 0.14, 0.11), 0.105));
	d = min(d, get_feather(w, vec3(0.0, -0.08, 0.10), vec3(-0.60, -0.10, 0.13), 0.090));
	d = min(d, get_feather(w, vec3(0.10, -0.02, 0.13), vec3(-0.36, 0.26, 0.17), 0.085));
	return min(d, get_feather(w, vec3(0.10, -0.06, 0.15), vec3(-0.34, 0.06, 0.18), 0.075));
}

vec2 map(vec3 p) {
	vec3 b = to_boot(p);
	vec2 found = vec2(max(get_boot(b), -limb(b, vec3(-0.10, 0.42, 0.0), vec3(-0.10, 0.80, 0.0), 0.16, 0.17)), LEATHER);
	found = nearer(found, vec2(get_sole(b), SOLE));
	found = nearer(found, vec2(get_boot_band(b, 0.50, 0.060, 0.040), BRASS));
	found = nearer(found, vec2(get_boot_band(b, -0.12, 0.036, 0.026), SOLE));
	found = nearer(found, vec2(get_wing(b), FEATHER));
	return nearer(found, vec2(egg(b - vec3(-0.02, -0.15, 0.41), vec3(0.095, 0.095, 0.050)), BRASS));
}

float relief(vec3 p, float part) {
	if (part == FEATHER) {
		return get_barbs(to_boot(p)) * 0.0028 + cloud(p * 9.0) * 0.012;
	}
	return part == BRASS ? get_metal_relief(p) : get_leather_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 b = to_boot(p);
	if (part == FEATHER) {
		float out_there = smoothstep(-0.05, -0.90, b.x);
		vec3 color = mix(vec3(0.10, 0.34, 0.29), vec3(0.58, 0.80, 0.70), out_there * mix(0.6, 1.2, cloud(p * 6.0)));
		Look look = matte(color * mix(0.84, 1.05, get_barbs(b) * 0.5 + 0.5), 0.6);
		look.glow = vec3(0.06, 0.20, 0.16) * edge * 0.8;
		return look;
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.68, 0.45, 0.17), p, edge);
	}
	return aged_leather(part == SOLE ? vec3(0.085, 0.045, 0.026) : vec3(0.30, 0.140, 0.058), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
