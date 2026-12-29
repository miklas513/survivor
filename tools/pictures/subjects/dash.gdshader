shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.80);
const float FALLOFF = 0.0;
const float BRASS = 1.0;
const float WIND = 2.0;

float get_chevron(vec3 c) {
	float across = c.x + abs(c.y) * 0.66;
	float d = max(abs(across + 0.13) - 0.130, abs(c.y) - 0.60 - across * 0.35);
	return max(max(d, abs(c.z) - 0.075), (d + abs(c.z)) * 0.7 - 0.012) * 0.75;
}

float get_streak(vec3 p, float height, float from, float to) {
	vec2 streak = bow(p, vec3(from, height, 0.0), vec3((from + to) * 0.5, height + 0.03, 0.0), vec3(to, height, 0.0));
	return streak.x - 0.050 * pow(streak.y, 0.6) * smoothstep(1.0, 0.9, streak.y) - 0.004;
}

vec2 map(vec3 p) {
	vec3 c = turn_y(p, 0.22);
	vec2 found = vec2(get_chevron(c - vec3(0.80, 0.0, 0.0)), BRASS);
	found = nearer(found, vec2(get_chevron(c - vec3(0.34, 0.0, 0.0)), BRASS));
	float wind = get_streak(c, 0.0, -0.84, -0.06);
	wind = min(wind, get_streak(c, 0.32, -0.78, -0.30));
	wind = min(wind, get_streak(c, -0.32, -0.78, -0.30));
	return nearer(found, vec2(wind, WIND));
}

float relief(vec3 p, float part) {
	return get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == WIND) {
		Look look = matte(vec3(0.10, 0.28, 0.40), 0.4);
		look.glow = vec3(0.10, 0.42, 0.62) * mix(0.6, 1.3, max(n.z, 0.0));
		return look;
	}
	Look look = aged_metal(vec3(1.1, 0.64, 0.16), p * 0.6, edge);
	look.color = max(look.color, vec3(0.62, 0.37, 0.10));
	look.metal = 0.82;
	look.glow = look.color * vec3(0.12, 0.09, 0.03);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
