shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.90);
const float FALLOFF = 0.0;
const float PAPER = 1.0;
const float BRASS = 2.0;
const float GEM = 3.0;
const float BACK = 4.0;
const vec2 CARD = vec2(0.34, 0.50);

vec3 to_card(vec3 p) {
	return turn_y(turn_z(p, 0.20), 0.28);
}

vec3 to_back(vec3 p) {
	return turn_z(to_card(p) + vec3(0.05, 0.0, 0.10), -0.24);
}

float get_arrow(vec3 p) {
	vec3 q = p.y + p.x * 0.35 > 0.0 ? p : vec3(-p.xy, p.z);
	float around = atan(q.x, q.y);
	float away = length(q.xy) - 0.76;
	float band = max(abs(away) - 0.080 * smoothstep(-1.0, 0.2, around), max(around - 1.12, -0.85 - around));
	vec2 head = vec2((around - 1.42) * 0.76, away);
	float point = max(abs(head.y) + head.x * 0.70 - 0.05, -head.x - 0.28);
	return max(min(band, point) * 0.7, abs(p.z) - 0.045);
}

vec2 map(vec3 p) {
	vec3 c = to_card(p);
	vec2 found = vec2(block(c, vec3(CARD, 0.028), 0.024), PAPER);
	found = nearer(found, vec2(block(to_back(p), vec3(CARD, 0.028), 0.024), BACK));
	vec2 q = abs(c.xy) - CARD + 0.055;
	found = nearer(found, vec2(max(abs(max(q.x, q.y)) - 0.014, abs(c.z - 0.03) - 0.012), BRASS));
	found = nearer(found, vec2(get_arrow(p), BRASS));
	return nearer(found, vec2(jewel(c - vec3(0.0, 0.0, 0.03), vec3(0.17, 0.25, 0.09)), GEM));
}

float relief(vec3 p, float part) {
	if (part == GEM) {
		return 0.0;
	}
	return part == BRASS ? get_metal_relief(p) : cloud(p * 9.0) * 0.010;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == GEM) {
		Look look = get_gem(vec3(0.24, 0.030, 0.80), p, n, 0.9);
		look.glow += vec3(0.09, 0.02, 0.28);
		return look;
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.86, 0.55, 0.18), p, edge);
	}
	if (part == BACK) {
		return matte(vec3(0.20, 0.045, 0.050) * mix(0.5, 1.3, cloud(p * 7.0)), 0.7);
	}
	return matte(mix(vec3(0.34, 0.22, 0.10), vec3(0.62, 0.50, 0.31), smoothstep(0.30, 0.55, cloud(p * 5.0))), 0.7);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
