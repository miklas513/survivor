shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.84);
const float FALLOFF = 0.0;
const float STONE = 1.0;
const float RUNE = 2.0;

float get_mark(vec2 m) {
	vec2 a = m - vec2(0.0, 0.20);
	float hook = abs(length(a) - 0.215) - 0.066;
	hook = max(hook, -max(a.x, a.y));
	hook = min(hook, length(a - vec2(-0.215, 0.0)) - 0.066);
	vec2 stem = bow(vec3(m, 0.0), vec3(0.0, -0.015, 0.0), vec3(0.001, -0.10, 0.0), vec3(0.0, -0.19, 0.0));
	return min(min(hook, stem.x - 0.066), length(m - vec2(0.0, -0.40)) - 0.082);
}

vec3 to_stone(vec3 p) {
	return turn_y(turn_z(p, 0.05), 0.16);
}

vec2 map(vec3 p) {
	vec3 s = to_stone(p);
	vec2 q = abs(s.xy);
	float hex = max(q.x, q.x * 0.5 + q.y * 0.866) - 0.70 + 0.05 * cloud(s * 3.0);
	float slab = max(hex, abs(s.z) - 0.115);
	slab = max(slab, (hex + 0.09 + (s.z - 0.115)) * 0.7);
	slab = max(slab, -max(max(abs(hex + 0.14) - 0.014, 0.095 - s.z), -hex - 0.3));
	vec2 found = vec2(slab * 0.75, STONE);
	return nearer(found, vec2(max(get_mark(s.xy), abs(s.z - 0.12) - 0.045) * 0.8, RUNE));
}

float relief(vec3 p, float part) {
	return part == STONE ? cloud(p * 8.0) * 0.040 + grain(p * 60.0) * 0.004 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == RUNE) {
		Look look = aged_metal(vec3(0.86, 0.80, 0.78), p, edge);
		look.glow = vec3(0.16, 0.14, 0.18);
		return look;
	}
	Look look = matte(mix(vec3(0.022, 0.021, 0.032), vec3(0.085, 0.080, 0.110), smoothstep(0.30, 0.66, cloud(p * 4.0))), 0.8);
	look.color += edge * 0.06;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
