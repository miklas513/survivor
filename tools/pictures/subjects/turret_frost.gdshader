shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.05, 0.98);
const float FALLOFF = 0.0;
const float STONE = 1.0;
const float ICE = 2.0;
const float IRON = 3.0;
const vec3 ICE_TINT = vec3(0.10, 0.46, 0.95);

vec3 to_tower(vec3 p) {
	return turn_y(turn_x(p - vec3(0.0, -0.82, 0.0), -0.22), 0.55);
}

vec2 map(vec3 p) {
	vec3 s = to_tower(p);
	vec3 a = vec3(abs(s.x), s.y, abs(s.z));
	float wide = 0.36 - 0.10 * s.y;
	float stone = block(s - vec3(0.0, 0.10, 0.0), vec3(0.47, 0.13, 0.47), 0.03);
	stone = min(stone, block(s - vec3(0.0, 0.42, 0.0), vec3(wide, 0.34, wide), 0.03));
	stone = min(stone, block(s - vec3(0.0, 0.78, 0.0), vec3(0.40, 0.065, 0.40), 0.02));
	stone += 0.02 * (cloud(s * 7.0) - 0.5);
	vec2 found = vec2(stone * 0.8, STONE);
	found = nearer(found, vec2(limb(a, vec3(0.32, 0.82, 0.32), vec3(0.40, 1.12, 0.40), 0.045, 0.006), IRON));
	float ice = get_shard(s - vec3(0.0, 1.02, 0.0), 0.72, 0.24, 0.185);
	ice = min(ice, get_shard(turn_z(s - vec3(0.10, 0.92, 0.06), 0.50), 0.44, 0.15, 0.105));
	ice = min(ice, get_shard(turn_z(s - vec3(-0.10, 0.92, 0.08), -0.55), 0.48, 0.15, 0.105));
	ice = min(ice, get_shard(turn_x(s - vec3(0.02, 0.90, 0.14), 0.60), 0.38, 0.15, 0.095));
	ice = min(ice, get_shard(turn_z(s - vec3(0.42, 0.10, 0.36), 0.30), 0.32, 0.12, 0.085));
	ice = min(ice, get_shard(turn_z(s - vec3(-0.42, 0.08, 0.38), -0.35), 0.38, 0.12, 0.095));
	return nearer(found, vec2(ice, ICE));
}

float relief(vec3 p, float part) {
	return part == STONE ? cloud(p * 9.0) * 0.03 : part == ICE ? cloud(p * 5.0) * 0.008 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == ICE) {
		return get_crystal(ICE_TINT, p, n, edge);
	}
	if (part == IRON) {
		return aged_metal(vec3(0.45, 0.48, 0.55), p, edge);
	}
	return matte(vec3(0.18, 0.20, 0.25) * mix(0.45, 1.3, cloud(p * 6.0)) + edge * 0.1, 0.85);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
