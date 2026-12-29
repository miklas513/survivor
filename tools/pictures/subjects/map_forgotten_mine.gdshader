shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.94);
const float FALLOFF = 0.0;
const float ROCK = 1.0;
const float WOOD = 2.0;
const float BLUE = 3.0;
const float PINK = 4.0;
const float IRON = 5.0;
const float LAMP = 6.0;

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	float rock = egg(s - vec3(0.0, 0.10, -0.16), vec3(0.84, 1.10, 0.60)) + 0.26 * (cloud(s * 2.3 + 3.0) - 0.5) * 2.0;
	rock = max(rock, -s.y - 0.16);
	vec3 m = s - vec3(0.0, 0.26, 0.30);
	float mouth = max(m.y > 0.0 ? length(m.xy) - 0.34 : abs(m.x) - 0.34, -s.z - 0.12);
	rock = max(rock, -mouth);
	rock = min(rock, get_island(s));
	vec2 found = vec2(rock * 0.75, ROCK);
	vec3 w = vec3(abs(s.x), s.y, s.z - 0.40);
	float wood = block(w - vec3(0.37, 0.26, 0.0), vec3(0.060, 0.33, 0.065), 0.012);
	wood = min(wood, block(turn_z(w - vec3(0.0, 0.60, 0.0), 0.0), vec3(0.50, 0.062, 0.075), 0.012));
	wood = min(wood, limb(w, vec3(0.34, 0.36, 0.02), vec3(0.18, 0.56, 0.02), 0.035, 0.035));
	float sleeper = abs(fract(s.z * 6.0) - 0.5) / 6.0 - 0.026;
	wood = min(wood, max(max(sleeper, abs(s.x) - 0.24), max(abs(s.y - 0.045) - 0.020, abs(s.z - 0.35) - 0.30)));
	found = nearer(found, vec2(wood * 0.9, WOOD));
	found = nearer(found, vec2(max(max(abs(w.x - 0.15) - 0.018, abs(s.y - 0.085) - 0.022), abs(s.z - 0.35) - 0.32), IRON));
	float blue = get_shard(turn_z(s - vec3(-0.03, 0.18, 0.02), -0.10), 0.36, 0.30, 0.105);
	blue = min(blue, get_shard(turn_z(s - vec3(-0.68, 0.10, 0.26), -0.28), 0.42, 0.20, 0.090));
	found = nearer(found, vec2(blue, BLUE));
	float pink = get_shard(turn_z(s - vec3(0.17, 0.12, 0.06), 0.24), 0.26, 0.20, 0.070);
	pink = min(pink, get_shard(turn_z(s - vec3(-0.20, 0.12, 0.08), -0.30), 0.22, 0.20, 0.060));
	pink = min(pink, get_shard(turn_z(s - vec3(0.66, 0.08, 0.28), 0.26), 0.36, 0.20, 0.080));
	found = nearer(found, vec2(pink, PINK));
	return nearer(found, vec2(egg(s - vec3(0.0, 0.47, 0.48), vec3(0.045, 0.060, 0.045)), LAMP));
}

float relief(vec3 p, float part) {
	if (part == ROCK) {
		return cloud(p * 7.0) * 0.050;
	}
	return part == WOOD ? grain(p * vec3(22.0, 9.0, 22.0)) * 0.012 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_scene(p);
	if (part == BLUE || part == PINK) {
		Look look = get_crystal(part == BLUE ? vec3(0.03, 0.40, 0.80) : vec3(0.60, 0.04, 0.42), p, n, edge);
		look.glow *= 1.5;
		return look;
	}
	if (part == LAMP) {
		return get_moon_look(vec3(2.0, 1.0, 0.25), vec3(0.5));
	}
	if (part == IRON) {
		return aged_metal(vec3(0.42, 0.37, 0.34), p, edge);
	}
	if (part == WOOD) {
		return aged_leather(vec3(0.27, 0.150, 0.075), p, edge);
	}
	Look look = matte(mix(vec3(0.075, 0.070, 0.095), vec3(0.26, 0.24, 0.29), smoothstep(0.30, 0.66, cloud(p * 4.0))) + edge * 0.06, 0.85);
	look.glow = vec3(0.03, 0.17, 0.32) * exp(-length(s - vec3(0.0, 0.20, 0.02)) * 4.5) * 1.6;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
