const vec3 FRAME = vec3(0.0, 0.0, 0.86);
const float FALLOFF = 0.0;
const float STONE = 1.0;
const float MARK = 2.0;
const float FACE = 0.17;
const float GROOVE = 0.052;

vec3 to_rune(vec3 p) {
	return turn_y(turn_x(turn_z(p, 0.05), -0.10), 0.26);
}

float get_tablet(vec3 s) {
	float d = block(s, vec3(0.54, 0.74, FACE), 0.10);
	d = max(d, dot(s.xy, normalize(vec2(1.0, 0.75))) - 0.70);
	d = max(d, dot(s.xy, normalize(vec2(-1.0, 0.55))) - 0.68);
	d = max(d, dot(s.xy, normalize(vec2(-0.9, -0.8))) - 0.72);
	d = max(d, dot(s.xy, normalize(vec2(0.8, -1.0))) - 0.74);
	return d + 0.07 * (cloud(s * 3.4 + 4.0) - 0.5);
}

vec2 map(vec3 p) {
	vec3 s = to_rune(p);
	float mark = get_mark(s.xy);
	float groove = max(mark - GROOVE, abs(s.z - FACE) - 0.10);
	float stone = carve(get_tablet(s), -groove, 0.03);
	float inlay = max(mark - GROOVE * 1.15, abs(s.z - FACE + 0.13) - 0.06);
	return nearer(vec2(stone * 0.65, STONE), vec2(inlay * 0.65, MARK));
}

float relief(vec3 p, float part) {
	return part == STONE ? cloud(p * 9.0) * 0.05 + grain(p * 55.0) * 0.004 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == MARK) {
		Look look = matte(TINT * 0.4, 0.3);
		look.glow = TINT * (0.55 + 0.5 * cloud(p * 7.0));
		return look;
	}
	vec3 s = to_rune(p);
	Look look = matte(mix(vec3(0.045, 0.047, 0.055), vec3(0.37, 0.36, 0.35), smoothstep(0.43, 0.60, cloud(s * 4.0))), 0.8);
	look.color += edge * 0.16;
	look.glow = TINT * 0.30 * smoothstep(0.20, 0.03, get_mark(s.xy)) * step(0.0, s.z);
	return look;
}

#include "light.gdshaderinc"
