shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.94);
const float FALLOFF = 0.0;
const float BALL = 1.0;
const float BRASS = 2.0;
const float LID = 3.0;
const vec3 LOOK_TURN = vec3(0.0, -0.08, 0.0);

float get_almond(vec2 a) {
	return max(length(a - vec2(0.0, -0.42)), length(a - vec2(0.0, 0.42))) - 0.88;
}

vec2 map(vec3 p) {
	float almond = get_almond(p.xy);
	vec2 found = vec2(max(ball(p - vec3(0.0, 0.0, -0.10), 0.46), almond), BALL);
	float lid = max(max(almond - 0.09, -almond - 0.075 + 0.02), abs(p.z - 0.12) - 0.10);
	found = nearer(found, vec2(lid * 0.8, LID));
	float rim = max(abs(almond - 0.105) - 0.045, abs(p.z - 0.08) - 0.13);
	vec3 q = vec3(abs(p.x), abs(p.y), p.z - 0.08);
	vec2 thorn = bow(q, vec3(0.80, 0.0, 0.0), vec3(0.90, 0.02, 0.0), vec3(0.97, 0.0, 0.0));
	rim = min(rim, thorn.x - mix(0.070, 0.004, thorn.y));
	for (int i = 0; i < 3; i++) {
		float x = float(i) * 0.30;
		float y = sqrt(0.985 * 0.985 - x * x) - 0.42;
		vec3 way = normalize(vec3(x * 0.9, 0.60, 0.0));
		rim = min(rim, limb(q, vec3(x, y, 0.0), vec3(x, y, 0.0) + way * (0.24 - 0.04 * float(i)), 0.060, 0.004));
	}
	return nearer(found, vec2(rim * 0.8, BRASS));
}

float relief(vec3 p, float part) {
	if (part == BALL) {
		return 0.0;
	}
	return part == BRASS ? get_metal_relief(p) : get_leather_relief(p) * 1.6;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BRASS) {
		return aged_metal(vec3(0.74, 0.47, 0.17), p, edge);
	}
	if (part == LID) {
		Look look = aged_leather(vec3(0.15, 0.055, 0.060), p, edge);
		look.skin = 0.4;
		return look;
	}
	float away = length(p.xy);
	float around = atan(p.y, p.x);
	float vein = smoothstep(0.030, 0.0, abs(cloud(vec3(p.xy * 6.0, 3.0)) - 0.5)) * smoothstep(0.24, 0.42, away);
	Look look = matte(mix(vec3(0.62, 0.52, 0.38), vec3(0.40, 0.03, 0.02), vein * 0.8), 0.12);
	look.skin = 0.3;
	if (away < 0.265) {
		float ray = grain(vec3(around * 9.0, away * 5.0, 2.0));
		look.color = mix(vec3(0.60, 0.20, 0.02), vec3(0.18, 0.030, 0.005), smoothstep(0.10, 0.26, away)) * mix(0.5, 1.3, ray);
		look.glow = vec3(0.95, 0.27, 0.015) * mix(0.25, 1.0, ray) * smoothstep(0.27, 0.12, away);
	}
	float slit = length(vec2(p.x * 2.6, p.y)) - 0.19;
	look.color *= smoothstep(-0.01, 0.02, slit);
	look.glow *= smoothstep(-0.01, 0.03, slit);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
