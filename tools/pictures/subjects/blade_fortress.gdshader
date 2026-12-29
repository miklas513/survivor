shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../sword.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float GOLD = 2.0;
const float HALO = 3.0;
const float CORE = 4.0;
const float EIGHTH = 0.78539816;

vec3 to_blade(vec3 p) {
	float turn = floor(atan(p.x, p.y) / EIGHTH + 0.5) * EIGHTH;
	return turn_z(p, turn) - vec3(0.0, 0.34, 0.10);
}

vec2 map(vec3 p) {
	vec3 s = to_blade(p);
	vec2 found = vec2(get_blade(s, 0.62, 0.150, 3.0) * 0.75, STEEL);
	float gold = block(s + vec3(0.0, 0.01, 0.0), vec3(0.105, 0.034, 0.055), 0.02);
	float boss = max(length(p.xy) - 0.300, abs(p.z - 0.10) - 0.080);
	boss = max(boss, -max(length(p.xy) - 0.215, 0.13 - p.z));
	found = nearer(found, vec2(min(gold, boss) * 0.8, GOLD));
	found = nearer(found, vec2(jewel(turn_z(p, EIGHTH) - vec3(0.0, 0.0, 0.16), vec3(0.185, 0.185, 0.13)), CORE));
	return nearer(found, vec2(get_halo(turn_z(p, 0.2618) + vec3(0.0, 0.0, 0.20), 0.68), HALO));
}

float relief(vec3 p, float part) {
	return part == CORE ? 0.0 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == CORE) {
		return get_gem(vec3(0.05, 0.42, 1.0), p, n, 1.3);
	}
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	if (part == GOLD) {
		return aged_metal(vec3(0.84, 0.54, 0.17), p, edge);
	}
	vec3 s = to_blade(p);
	Look look = aged_metal(vec3(0.60, 0.72, 0.84), p, edge);
	look.glow = vec3(0.12, 0.75, 1.5) * smoothstep(0.020, 0.006, abs(s.x)) * smoothstep(0.50, 0.36, s.y);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
