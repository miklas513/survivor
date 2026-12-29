shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.02, 0.92);
const float FALLOFF = 0.0;
const float LEATHER = 1.0;
const float PAPER = 2.0;
const float CRYSTAL = 3.0;
const float BRASS = 4.0;

vec3 to_book(vec3 p) {
	return turn_x(p - vec3(0.0, -0.32, 0.0), -0.86);
}

float get_swell(float x) {
	return 0.17 * sin(clamp(x / 0.80, 0.0, 1.0) * 2.75 + 0.25) + 0.04;
}

vec2 map(vec3 p) {
	vec3 q = mirror(to_book(p));
	float top = get_swell(q.x);
	float paper = max(max(q.x - 0.80, abs(q.z) - 0.54), max(q.y - top, -q.y - 0.02));
	vec2 found = vec2(paper * 0.7, PAPER);
	found = nearer(found, vec2(block(q - vec3(0.44, -0.055, 0.0), vec3(0.45, 0.032, 0.61), 0.02), LEATHER));
	found = nearer(found, vec2(limb(q, vec3(0.0, top * 0.6, 0.56), vec3(0.0, -0.05, 0.78), 0.030, 0.034), CRYSTAL));
	vec2 corner = vec2(0.90 - q.x, 0.62 - abs(q.z));
	float brass = max(max(corner.x + corner.y - 0.22, -min(corner.x, corner.y)) * 0.7, abs(q.y + 0.055) - 0.045);
	found = nearer(found, vec2(brass, BRASS));
	return nearer(found, vec2(get_shard(turn_y(p - vec3(0.0, 0.46, 0.10), 0.3), 0.42, 0.40, 0.200), CRYSTAL));
}

float relief(vec3 p, float part) {
	if (part == CRYSTAL) {
		return 0.0;
	}
	return part == PAPER ? cloud(p * 9.0) * 0.010 : get_leather_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == CRYSTAL) {
		Look look = get_crystal(vec3(0.02, 0.44, 0.72), p, n, edge);
		look.glow *= 1.4;
		return look;
	}
	if (part == LEATHER) {
		return aged_leather(vec3(0.15, 0.050, 0.22), p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.72, 0.46, 0.17), p, edge);
	}
	vec3 b = to_book(p);
	float line = smoothstep(0.20, 0.34, abs(fract(b.z * 8.5) - 0.5)) * step(abs(abs(b.x) - 0.42), 0.27 - 0.10 * step(0.6, hash11(floor(b.z * 8.5) + sign(b.x) * 9.0))) * step(abs(b.z), 0.44);
	line *= step(0.36, grain(vec3(b.x * 34.0, floor(b.z * 8.5), 1.0)));
	vec3 color = vec3(0.62, 0.49, 0.30) * mix(0.55, 1.15, cloud(p * 5.0));
	Look look = matte(mix(color, vec3(0.09, 0.045, 0.03), line * 0.85), 0.75);
	look.glow = vec3(0.02, 0.16, 0.22) * exp(-length(p - vec3(0.0, 0.10, 0.10)) * 4.0) * 2.0;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
