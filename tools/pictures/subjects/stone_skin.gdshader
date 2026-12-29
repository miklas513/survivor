shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, -0.02, 0.86);
const float FALLOFF = 0.0;
const float STONE = 1.0;
const float IRON = 2.0;

vec3 to_shield(vec3 p) {
	return turn_y(p, 0.32);
}

float get_outline(vec2 s) {
	float x = abs(s.x);
	float lower = length(vec2(x + 0.42, s.y - 0.20)) - 1.06;
	return max(max(lower, x - 0.64), s.y - 0.70 + 0.10 * cos(x * 4.6));
}

vec2 map(vec3 p) {
	vec3 s = to_shield(p);
	float outline = get_outline(s.xy);
	float bulge = 0.16 - 0.30 * dot(s.xy, s.xy) * 0.6;
	float cells = 1.0;
	float second = 1.0;
	vec2 at = s.xy * 3.1 + 0.3 * vec2(cloud(s * 3.0), cloud(s * 3.0 + 9.0));
	vec2 cell = floor(at);
	for (int i = 0; i < 9; i++) {
		vec2 corner = cell + vec2(float(i % 3) - 1.0, float(i / 3) - 1.0);
		vec2 spot = corner + vec2(hash13(vec3(corner, 3.0)), hash13(vec3(corner, 8.0)));
		float away = length(at - spot);
		if (away < cells) {
			second = cells;
			cells = away;
		} else {
			second = min(second, away);
		}
	}
	float gap = smoothstep(0.16, 0.0, second - cells);
	float slab = max(outline + 0.05, abs(s.z - bulge) - 0.09 + 0.070 * gap);
	vec2 found = vec2(slab * 0.5, STONE);
	float rim = max(abs(outline) - 0.060, abs(s.z - bulge) - 0.115);
	vec3 q = mirror(s);
	rim = min(rim, ball(q - vec3(0.54, 0.58, 0.115), 0.048));
	rim = min(rim, ball(q - vec3(0.60, 0.10, 0.175), 0.048));
	rim = min(rim, ball(q - vec3(0.40, -0.42, 0.18), 0.048));
	return nearer(found, vec2(rim * 0.7, IRON));
}

float relief(vec3 p, float part) {
	return part == STONE ? cloud(p * 9.0) * 0.045 + grain(p * 60.0) * 0.004 : get_metal_relief(p) * 1.6;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == IRON) {
		return aged_metal(vec3(0.46, 0.43, 0.40), p, edge);
	}
	Look look = matte(mix(vec3(0.13, 0.135, 0.15), vec3(0.40, 0.40, 0.40), smoothstep(0.30, 0.66, cloud(p * 4.0))), 0.85);
	look.color += edge * 0.12;
	look.color = mix(look.color, vec3(0.085, 0.13, 0.040), smoothstep(0.56, 0.66, cloud(p * 5.0 + 13.0)) * 0.7);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
