shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(-0.01, -0.03, 0.85);
const float FALLOFF = 0.0;
const float FANG = 1.0;
const float SILVER = 2.0;
const float GRIP = 3.0;
const float GEM = 4.0;

vec3 to_dagger(vec3 p) {
	return turn_y(turn_z(p - vec3(-0.38, -0.38, 0.0), 0.7854), 0.12);
}

vec2 map(vec3 p) {
	vec3 s = to_dagger(p);
	vec3 f = s * vec3(1.0, 1.0, 1.7);
	vec2 spine = bow(f, vec3(0.0, 0.06, 0.0), vec3(-0.26, 0.72, 0.0), vec3(0.24, 1.32, 0.0));
	float fang = spine.x - mix(0.215, 0.006, pow(spine.y, 1.25));
	fang += 0.010 * sin(spine.y * 26.0 + s.x * 6.0) * smoothstep(0.9, 0.3, spine.y);
	vec2 found = vec2(fang * 0.5, FANG);
	vec3 q = mirror(s);
	vec2 claw = bow(q, vec3(0.05, 0.0, 0.05), vec3(0.34, 0.02, 0.10), vec3(0.23, 0.36, 0.05));
	found = nearer(found, vec2(claw.x - mix(0.066, 0.006, claw.y), SILVER));
	claw = bow(s, vec3(0.0, -0.02, 0.06), vec3(0.0, 0.10, 0.26), vec3(0.01, 0.34, 0.13));
	found = nearer(found, vec2(claw.x - mix(0.055, 0.006, claw.y), SILVER));
	found = nearer(found, vec2(egg(s - vec3(0.0, -0.01, 0.0), vec3(0.135, 0.090, 0.110)), SILVER));
	float twist = 0.009 * sin(s.y * 62.0 + atan(s.x, s.z));
	found = nearer(found, vec2((limb(s, vec3(0.0, -0.06, 0.0), vec3(0.0, -0.40, 0.0), 0.058, 0.062) - twist) * 0.8, GRIP));
	found = nearer(found, vec2(hoop(s - vec3(0.0, -0.415, 0.0), 0.052, 0.028), SILVER));
	return nearer(found, vec2(jewel(s - vec3(0.0, -0.50, 0.0), vec3(0.085, 0.120, 0.085)), GEM));
}

float relief(vec3 p, float part) {
	if (part == FANG) {
		vec3 s = to_dagger(p);
		return cloud(s * vec3(16.0, 4.0, 16.0)) * 0.018;
	}
	if (part == GEM) {
		return 0.0;
	}
	return part == GRIP ? get_leather_relief(p) : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == FANG) {
		vec3 s = to_dagger(p);
		float up = smoothstep(0.1, 1.2, s.y);
		vec3 tint = mix(vec3(0.20, 0.40, 0.58), vec3(0.03, 0.26, 0.78), up);
		Look look = get_gem(tint, p, n, mix(0.10, 0.60, up));
		look.color = tint * mix(0.7, 0.45, up) * mix(0.6, 1.15, cloud(s * vec3(13.0, 4.0, 13.0)));
		look.rough = 0.16;
		look.glow += vec3(0.30, 0.55, 0.70) * edge * 0.25;
		return look;
	}
	if (part == GEM) {
		return get_gem(vec3(0.08, 0.48, 0.90), p, n, 0.8);
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.030, 0.060, 0.125), p, edge);
	}
	return aged_metal(vec3(0.56, 0.60, 0.67), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
