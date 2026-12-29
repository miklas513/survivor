shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.84);
const float FALLOFF = 0.0;
const float PAINT = 1.0;
const float STEEL = 2.0;
const float CRYSTAL = 3.0;
const float SPARK = 4.0;

vec3 to_magnet(vec3 p) {
	return turn_y(turn_z(p, 0.16), 0.30);
}

float get_bar(vec3 m) {
	vec2 path = m.y < -0.14 ? vec2(length(vec2(m.x, m.y + 0.14)) - 0.40, 0.0) : vec2(abs(m.x) - 0.40, 0.0);
	vec2 q = abs(vec2(path.x, m.z)) - vec2(0.170, 0.135) + 0.035;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 0.035;
}

vec2 map(vec3 p) {
	vec3 m = to_magnet(p);
	float bar = get_bar(m);
	vec2 found = vec2(max(bar, m.y - 0.38), PAINT);
	float tips = max(bar - 0.012, abs(m.y - 0.50) - 0.16);
	vec3 q = mirror(m);
	tips = min(tips, max(bar - 0.028, abs(m.y - 0.30) - 0.040));
	tips = min(tips, ball(q - vec3(0.40, 0.08, 0.140), 0.040));
	tips = min(tips, ball(m - vec3(0.0, -0.545, 0.140), 0.042));
	found = nearer(found, vec2(tips, STEEL));
	found = nearer(found, vec2(get_shard(turn_y(m - vec3(0.0, 0.34, 0.0), 0.4), 0.30, 0.28, 0.140), CRYSTAL));
	float arc = length(vec2(m.y - 0.66 - 0.13 * cos(clamp(m.x / 0.40, -1.0, 1.0) * 1.5708) - 0.028 * sin(m.x * 34.0), m.z)) - 0.017;
	return nearer(found, vec2(max(arc, abs(m.x) - 0.38) * 0.6, SPARK));
}

float relief(vec3 p, float part) {
	return part == PAINT || part == STEEL ? get_metal_relief(p) * 1.6 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == STEEL) {
		return aged_metal(vec3(0.66, 0.67, 0.70), p, edge);
	}
	if (part == CRYSTAL) {
		Look look = get_crystal(vec3(0.02, 0.62, 0.52), p, n, edge);
		look.glow *= 1.5;
		return look;
	}
	if (part == SPARK) {
		Look look = matte(vec3(0.0), 1.0);
		look.glow = vec3(0.25, 1.1, 0.95);
		return look;
	}
	float chipped = smoothstep(0.56, 0.60, cloud(p * 6.0 + 4.0) + edge * 0.22);
	Look bare = aged_metal(vec3(0.34, 0.33, 0.35), p, edge);
	Look look = matte(vec3(0.40, 0.022, 0.018) * mix(0.45, 1.2, cloud(p * 4.0)), 0.40);
	return chipped > 0.5 ? bare : look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
