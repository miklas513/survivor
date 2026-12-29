shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../diorama.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.10, 0.98);
const float FALLOFF = 0.0;
const float GROUND = 1.0;
const float VOID = 2.0;
const float STONE = 3.0;
const float CRYSTAL = 4.0;
const float EYES = 5.0;
const float SHADE = 6.0;
const vec3 CORE = vec3(0.0, 0.92, 0.0);

float get_shade(vec3 g) {
	float d = blend(ball(g - vec3(0.0, 0.40, 0.0), 0.110), limb(g, vec3(0.0, 0.28, 0.0), vec3(0.0, 0.0, 0.0), 0.095, 0.185), 0.10);
	return (d + 0.05 * (cloud(g * 7.0) - 0.5)) * 0.75;
}

float get_eyes(vec3 g) {
	return egg(vec3(abs(g.x) - 0.045, g.y - 0.41, g.z - 0.105), vec3(0.028, 0.018, 0.022));
}

vec2 map(vec3 p) {
	vec3 s = to_scene(p);
	vec2 found = vec2(get_island(s), GROUND);
	float width = 0.170 - 0.09 * clamp(s.y / 0.7, 0.0, 1.0);
	float stone = block(turn_y(s - vec3(0.0, 0.30, 0.0), 0.5), vec3(width, 0.36, width), 0.01);
	stone = min(stone, block(turn_y(s - vec3(0.0, 0.05, 0.0), 0.5), vec3(0.26, 0.06, 0.26), 0.01));
	float away = length(s.xy - CORE.xy);
	float arc = max(abs(away - 0.36) - 0.055 * smoothstep(1.0, -0.6, (s.y - CORE.y) / 0.36), abs(s.z) - 0.050);
	stone = min(stone, max(arc, s.y - CORE.y - 0.20));
	stone = min(stone, max(max(abs(s.x), abs(s.z)) - 0.06, abs(s.y - 0.62) - 0.06));
	found = nearer(found, vec2(stone * 0.85, STONE));
	found = nearer(found, vec2(get_shard(s - CORE, 0.27, 0.27, 0.140), CRYSTAL));
	found = nearer(found, vec2(max(abs(length((s - CORE).xy) - 0.55 - 0.03 * sin(atan(s.x, s.y - CORE.y) * 7.0)) - 0.020, abs(s.z + 0.12) - 0.012) * 0.7, VOID));
	vec3 a = turn_y(s - vec3(-0.50, 0.0, 0.18), -0.25);
	vec3 b = turn_y(s - vec3(0.52, 0.0, 0.12), 0.0) / 1.15;
	found = nearer(found, vec2(min(get_shade(a), get_shade(b)), SHADE));
	return nearer(found, vec2(min(get_eyes(a), get_eyes(b)), EYES));
}

float relief(vec3 p, float part) {
	return part == GROUND || part == STONE ? cloud(p * 10.0) * 0.035 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_scene(p);
	if (part == CRYSTAL) {
		Look look = get_crystal(vec3(0.34, 0.10, 0.95), p, n, edge);
		look.glow = look.glow * 1.8 + vec3(0.30, 0.16, 0.65);
		return look;
	}
	if (part == EYES) {
		return get_moon_look(vec3(1.3, 0.35, 2.2), vec3(0.5));
	}
	if (part == VOID) {
		return get_moon_look(vec3(0.30, 0.07, 0.72), p * 2.0);
	}
	float near_core = exp(-length(s - CORE) * 2.6);
	if (part == SHADE) {
		Look look = get_cloth(vec3(0.050, 0.030, 0.085), p, edge);
		look.glow = vec3(0.10, 0.03, 0.22) * pow(1.0 - max(n.z, 0.0), 2.0);
		return look;
	}
	Look look = part == STONE ? matte(vec3(0.110, 0.095, 0.150) * mix(0.4, 1.5, cloud(p * 6.0)) + edge * 0.06, 0.7) : get_ground(vec3(0.095, 0.065, 0.140), vec3(0.120, 0.095, 0.160), s, n, edge);
	look.glow = vec3(0.30, 0.09, 0.75) * near_core * 1.2 + vec3(0.32, 0.05, 0.75) * smoothstep(0.022, 0.004, abs(cloud(s * 3.5 + 6.0) - 0.5)) * float(part == GROUND);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
