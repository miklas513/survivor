shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, -0.09, 0.78);
const float FALLOFF = 0.0;
const float SILVER = 1.0;
const float BLOOD = 2.0;
const float RUBY = 3.0;

vec3 to_cup(vec3 p) {
	return turn_x(p - vec3(0.0, -0.10, 0.0), -0.42);
}

float get_drop(vec3 p, vec3 at, float radius) {
	return blend(ball(p - at, radius), limb(p, at, at + vec3(0.0, radius * 2.3, 0.0), radius * 0.75, 0.004), 0.05);
}

vec2 map(vec3 p) {
	vec3 c = to_cup(p);
	float bowl = egg(c - vec3(0.0, 0.26, 0.0), vec3(0.50, 0.56, 0.50));
	bowl = max(bowl, c.y - 0.28);
	bowl = max(bowl, -egg(c - vec3(0.0, 0.28, 0.0), vec3(0.44, 0.40, 0.44)));
	bowl = min(bowl, hoop(c - vec3(0.0, 0.28, 0.0), 0.475, 0.036));
	float stem = blend(limb(c, vec3(0.0, -0.26, 0.0), vec3(0.0, -0.60, 0.0), 0.085, 0.070), egg(c - vec3(0.0, -0.40, 0.0), vec3(0.135, 0.075, 0.135)), 0.05);
	float foot = blend(max(length(c.xz) - 0.34, abs(c.y + 0.70) - 0.035), stem, 0.12);
	float silver = min(bowl, foot);
	float around = atan(c.x, c.z);
	vec3 q = turn_y(c, floor(around / 1.0472 + 0.5) * -1.0472);
	vec2 thorn = bow(q, vec3(0.0, -0.20, 0.26), vec3(0.0, -0.10, 0.60), vec3(0.0, 0.12, 0.56));
	silver = min(silver, (thorn.x - mix(0.050, 0.008, thorn.y)) * 0.8);
	vec2 found = vec2(silver, SILVER);
	float blood = max(length(c.xz) - 0.46, abs(c.y - 0.235) - 0.03 - 0.010 * sin(length(c.xz) * 26.0));
	blood = blend(blood, limb(c, vec3(-0.22, 0.30, 0.46), vec3(-0.215, -0.06, 0.475), 0.052, 0.060), 0.05);
	blood = min(blood, limb(c, vec3(0.16, 0.30, 0.48), vec3(0.16, 0.12, 0.505), 0.036, 0.044));
	blood = min(blood, get_drop(p, vec3(0.0, 0.40, 0.02), 0.115));
	found = nearer(found, vec2(blood, BLOOD));
	return nearer(found, vec2(egg(c - vec3(0.0, 0.06, 0.475), vec3(0.075, 0.095, 0.05)), RUBY));
}

float relief(vec3 p, float part) {
	return part == SILVER ? get_metal_relief(p) * 1.5 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == SILVER) {
		return aged_metal(vec3(0.50, 0.46, 0.45), p, edge);
	}
	if (part == RUBY) {
		return get_gem(vec3(0.9, 0.01, 0.02), p, n, 0.9);
	}
	Look look = matte(vec3(0.36, 0.004, 0.008), 0.14);
	look.glow = vec3(0.20, 0.002, 0.004);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
