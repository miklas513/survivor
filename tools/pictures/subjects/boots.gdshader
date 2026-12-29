shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../boot.gdshaderinc"

const vec3 FRAME = vec3(0.0, -0.09, 0.83);
const float FALLOFF = 0.0;
const float LEATHER = 1.0;
const float SOLE = 2.0;
const float STRAP = 3.0;
const float BRASS = 4.0;
const float FLEECE = 5.0;

vec3 to_front(vec3 p) {
	return turn_y(p - vec3(-0.16, -0.02, 0.18), 0.30);
}

vec3 to_back(vec3 p) {
	return turn_y(p - vec3(0.27, 0.14, -0.42), 0.16);
}

vec2 get_one(vec3 b) {
	vec2 found = vec2(get_boot(b), LEATHER);
	found.x = max(found.x, -limb(b, vec3(-0.10, 0.40, 0.0), vec3(-0.10, 0.80, 0.0), 0.15, 0.16));
	found = nearer(found, vec2(get_sole(b), SOLE));
	float cuff = get_boot_band(b, 0.47, 0.105, 0.050);
	cuff += (cloud(b * 16.0) - 0.5) * 0.05;
	found = nearer(found, vec2(cuff * 0.7, FLEECE));
	found = nearer(found, vec2(get_boot_band(b, 0.10 + b.x * 0.10, 0.045, 0.026), STRAP));
	found = nearer(found, vec2(get_boot_band(b, -0.12 + b.x * 0.10, 0.045, 0.026), STRAP));
	vec3 buckle = b - vec3(0.02, 0.105, 0.178);
	buckle.y += step(b.y, 0.0) * 0.222;
	buckle.z += step(b.y, 0.0) * 0.012;
	float frame = max(block(buckle, vec3(0.060, 0.066, 0.022), 0.015), -block(buckle, vec3(0.032, 0.038, 0.08), 0.01));
	return nearer(found, vec2(frame, BRASS));
}

vec2 map(vec3 p) {
	return nearer(get_one(to_front(p)), get_one(to_back(p)));
}

float relief(vec3 p, float part) {
	if (part == BRASS) {
		return get_metal_relief(p);
	}
	return part == FLEECE ? cloud(p * 26.0) * 0.03 : get_leather_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	float behind = smoothstep(-0.05, -0.30, p.z);
	Look look = aged_leather(vec3(0.27, 0.115, 0.043), p, edge);
	if (part == SOLE) {
		look = aged_leather(vec3(0.090, 0.050, 0.030), p, edge);
	} else if (part == STRAP) {
		look = aged_leather(vec3(0.100, 0.050, 0.028), p, edge);
	} else if (part == BRASS) {
		look = aged_metal(vec3(0.66, 0.42, 0.17), p, edge);
	} else if (part == FLEECE) {
		look = matte(mix(vec3(0.26, 0.20, 0.14), vec3(0.74, 0.64, 0.49), cloud(p * 22.0)), 0.9);
		look.fuzz = 0.7;
	}
	look.color *= mix(1.0, 0.55, behind);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
