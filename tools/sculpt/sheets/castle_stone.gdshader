shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"

uniform int layer;

const vec2 METERS = vec2(3.2, 2.4);
const float WALL_SHARE = 0.75;
const float COURSES = 8.0;
const float BLOCKS = 5.0;
const vec3 STONE_DARK = vec3(0.075, 0.075, 0.088);
const vec3 STONE_PALE = vec3(0.180, 0.172, 0.176);
const vec3 STONE_WARM = vec3(0.150, 0.122, 0.104);
const vec3 MORTAR = vec3(0.048, 0.045, 0.047);
const vec3 BLOOD_CLOTH = vec3(0.150, 0.012, 0.016);
const vec3 GOLD = vec3(0.300, 0.180, 0.055);
const vec3 BONE = vec3(0.300, 0.255, 0.175);

struct Look {
	vec3 color;
	float height;
	float glow;
	float metal;
	float cover;
};

Look get_masonry(vec2 uv) {
	float grit = wrapped_cloud(uv, 48.0, 3.0);
	float worn = wrapped_cloud(uv, 7.0, 5.0);
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 12.0, 31.0), wrapped_cloud(uv, 12.0, 37.0)) - 0.5) * 0.014;
	float row = floor(bent.y * COURSES);
	float shifted = bent.x * BLOCKS + mod(row, 2.0) * 0.5 + hash21(vec2(mod(row, COURSES), 9.0)) * 0.3;
	vec2 inside = vec2(fract(shifted), fract(bent.y * COURSES));
	vec2 id = vec2(mod(floor(shifted), BLOCKS), mod(row, COURSES)) + 21.0;
	vec2 size = METERS / vec2(BLOCKS, COURSES);
	float cut = mix(0.35, 0.65, hash21(id + 2.0));
	if (hash21(id + 7.0) < 0.35) {
		float part = step(cut, inside.x);
		inside.x = part > 0.5 ? (inside.x - cut) / (1.0 - cut) : inside.x / cut;
		size.x *= part > 0.5 ? 1.0 - cut : cut;
		id += part * 31.0;
	}
	vec2 rim = min(inside, 1.0 - inside) * size;
	float corner = (rim.x + rim.y - mix(0.01, 0.10, pow(hash21(id + 5.0), 3.0))) * 0.7;
	float edge = min(min(rim.x, rim.y), corner) - 0.001 - 0.011 * wrapped_cloud(uv, 30.0, 11.0);
	float body = smoothstep(0.0, 0.017, edge);
	float chips = smoothstep(0.58, 0.68, wrapped_cloud(uv, 22.0, 15.0));
	float height = body * (0.040 + hash21(id + 1.0) * 0.030) + grit * 0.010 + worn * 0.010 - chips * 0.010;
	vec3 stone = mix(STONE_DARK, STONE_PALE, clamp(hash21(id + 3.0) * 0.6 + worn * 0.6 - 0.08, 0.0, 1.0));
	stone = mix(stone, STONE_WARM * (0.6 + worn * 0.7), step(0.70, hash21(id + 4.0)) * 0.75);
	stone *= mix(0.62, 1.25, grit) * mix(0.70, 1.0, smoothstep(0.0, 0.09, edge));
	stone += vec3(0.040, 0.039, 0.040) * smoothstep(0.045, 0.02, edge) * body * worn * 1.4;
	float streak = smoothstep(0.55, 0.75, wrapped_cloud(vec2(uv.x, uv.y * 0.12), 26.0, 51.0));
	stone *= 1.0 - streak * 0.35;
	return Look(mix(MORTAR * mix(0.5, 1.6, grit), stone, body), height, 0.0, 0.0, 1.0);
}

Look get_banner(vec2 p) {
	float weave = 0.88 + 0.12 * sin(p.y * 620.0) * sin(p.x * 310.0);
	float folds = 0.5 + 0.5 * sin(p.x * 17.0 + sin(p.y * 5.0) * 0.8);
	float grime = wrapped_cloud(p * vec2(1.0, 2.0), 9.0, 61.0);
	Look cloth = Look(BLOOD_CLOTH * weave * mix(0.45, 1.25, folds) * mix(0.55, 1.2, grime), folds * 0.05, 0.0, 0.0, 1.0);
	vec2 q = (p - vec2(0.5, 0.42)) * vec2(1.0, 2.0);
	float ring = abs(length(q) - 0.30) - 0.026;
	float wings = min(stroke(vec2(abs(q.x), q.y), vec2(0.02, 0.03), vec2(0.20, -0.10), 0.055, 0.012), stroke(vec2(abs(q.x), q.y), vec2(0.02, 0.03), vec2(0.17, 0.07), 0.045, 0.010));
	float emblem = min(ring, min(wings, stroke(q, vec2(0.0, -0.10), vec2(0.0, 0.17), 0.030, 0.008)));
	float trim = min(min(p.x, 1.0 - p.x) - 0.075, 0.95);
	float gold = max(smoothstep(0.012, -0.012, emblem), smoothstep(0.025, 0.0, abs(trim)));
	cloth.color = mix(cloth.color, GOLD * mix(0.4, 1.1, grime) * mix(0.6, 1.1, folds), gold * smoothstep(0.30, 0.45, grime));
	float hem = 0.90 - 0.10 * abs(p.x - 0.5) * 2.0 - 0.16 * wrapped_cloud(vec2(p.x, 0.3), 9.0, 71.0) - 0.05 * wrapped_cloud(vec2(p.x, 0.7), 40.0, 73.0);
	float holes = wrapped_cloud(p * vec2(1.0, 2.0), 8.0, 81.0);
	cloth.cover = step(p.y, hem) * step(0.02, p.x) * step(p.x, 0.98) * step(holes, 0.68 + 0.2 * (1.0 - p.y));
	return cloth;
}

Look get_crack(vec2 p) {
	Look look = Look(vec3(0.05, 0.02, 0.01), 0.0, 0.0, 0.0, 0.0);
	float away = 9.0;
	vec2 from = vec2(0.52, 0.02);
	for (int piece = 0; piece < 7; piece++) {
		float share = float(piece + 1) / 7.0;
		vec2 to = vec2(0.5 + (hash21(vec2(float(piece), 5.0)) - 0.5) * 0.34, share * 0.94 + 0.02);
		away = min(away, stroke(p, from, to, 0.026 * sin(share * 3.0) + 0.006, 0.026 * sin(share * 3.0) + 0.004));
		vec2 off = to + vec2((hash21(vec2(float(piece), 8.0)) - 0.5) * 0.75, 0.10);
		away = min(away, stroke(p, to, off, 0.013, 0.001));
		from = to;
	}
	away += (wrapped_cloud(p, 24.0, 91.0) - 0.5) * 0.020;
	look.cover = step(away, 0.022);
	float heat = smoothstep(0.010, -0.012, away);
	look.color = mix(vec3(0.030, 0.022, 0.020), vec3(1.0, 0.34, 0.07), heat);
	look.glow = heat;
	look.height = smoothstep(-0.02, 0.02, away) * 0.03;
	return look;
}

void add_bone(inout Look look, vec2 p, vec2 a, vec2 b, float width) {
	float away = stroke(p, a, b, width, width * 0.8);
	vec2 side = normalize(vec2(a.y - b.y, b.x - a.x)) * width * 0.9;
	away = min(away, min(length(p - a - side), length(p - a + side)) - width * 1.25);
	away = min(away, min(length(p - b - side), length(p - b + side)) - width * 1.15);
	if (away < 0.0) {
		float dome = sqrt(clamp(-away / width, 0.0, 1.0));
		look = Look(BONE * mix(0.35, 1.0, dome) * mix(0.55, 1.15, wrapped_cloud(p, 40.0, 7.0)), 0.02 + dome * 0.05, 0.0, 0.0, 1.0);
	}
}

void add_skull(inout Look look, vec2 p, vec2 place, float turn) {
	vec2 q = turned(turn) * (p - place);
	float away = min(length(q / vec2(1.0, 1.08)) - 0.115, max(abs(q.x) - 0.062, abs(q.y - 0.125) - 0.055));
	if (away < 0.0) {
		float dome = sqrt(clamp(-away / 0.09, 0.0, 1.0));
		look = Look(BONE * mix(0.40, 1.1, dome) * mix(0.6, 1.15, wrapped_cloud(p, 32.0, 7.0)), 0.03 + dome * 0.09, 0.0, 0.0, 1.0);
		float sockets = min(length(vec2(abs(q.x) - 0.045, q.y - 0.035)) - 0.031, length((q - vec2(0.0, 0.088)) * vec2(1.6, 1.0)) - 0.016);
		float teeth = max(abs(q.y - 0.150) - 0.020, abs(fract(q.x * 38.0) - 0.5) * 0.026 - 0.004);
		look.color *= 1.0 - 0.92 * smoothstep(0.008, -0.006, min(sockets, teeth));
	}
}

Look get_bones(vec2 p) {
	Look look = Look(vec3(0.02), 0.0, 0.0, 0.0, 0.0);
	add_bone(look, p, vec2(0.12, 0.20), vec2(0.44, 0.34), 0.019);
	add_bone(look, p, vec2(0.52, 0.80), vec2(0.88, 0.62), 0.021);
	add_bone(look, p, vec2(0.18, 0.76), vec2(0.36, 0.90), 0.014);
	for (int rib = 0; rib < 5; rib++) {
		float share = float(rib) / 4.0;
		vec2 root = vec2(0.40 + share * 0.24, 0.40 + share * 0.10);
		add_bone(look, p, root, root + vec2(-0.09, 0.17 - share * 0.04), 0.009);
		add_bone(look, p, root, root + vec2(0.08, -0.16 + share * 0.05), 0.009);
	}
	add_bone(look, p, vec2(0.36, 0.38), vec2(0.70, 0.53), 0.016);
	add_skull(look, p, vec2(0.80, 0.26), 0.7);
	return look;
}

Look get_carpet(vec2 p) {
	float weave = 0.86 + 0.14 * sin(p.y * 500.0) * sin(p.x * 500.0);
	float grime = wrapped_cloud(p, 7.0, 101.0);
	Look cloth = Look(BLOOD_CLOTH * 0.95 * weave * mix(0.35, 1.25, grime), weave * 0.004 + grime * 0.020, 0.0, 0.0, 1.0);
	float rim = min(p.x, 1.0 - p.x);
	vec2 tile = abs(fract(p * vec2(3.0, 3.0)) - 0.5);
	float pattern = abs(tile.x + tile.y - 0.34) - 0.030;
	pattern = min(pattern, length(tile) - 0.055);
	float border = min(abs(rim - 0.13) - 0.016, abs(rim - 0.07) - 0.008);
	float gold = max(smoothstep(0.012, -0.012, pattern) * step(0.17, rim) * 0.55, smoothstep(0.008, -0.004, border));
	cloth.color = mix(cloth.color, GOLD * 0.95 * weave * mix(0.3, 1.1, grime), gold * smoothstep(0.28, 0.5, grime));
	float ragged = 0.03 + 0.07 * wrapped_cloud(p, 13.0, 111.0);
	cloth.cover = step(ragged, min(rim + 0.02, min(p.y, 1.0 - p.y))) * step(wrapped_cloud(p, 6.0, 121.0), 0.66);
	return cloth;
}

Look get_iron(vec2 p) {
	float rust = wrapped_cloud(p, 10.0, 131.0);
	return Look(mix(vec3(0.060, 0.060, 0.068), vec3(0.120, 0.050, 0.024), smoothstep(0.45, 0.65, rust)), rust * 0.03, 0.0, 1.0 - smoothstep(0.45, 0.65, rust), 1.0);
}

Look get_wax(vec2 p) {
	float drip = wrapped_cloud(vec2(p.x, p.y * 0.2), 12.0, 141.0);
	return Look(vec3(0.42, 0.33, 0.20) * mix(0.55, 1.1, drip), drip * 0.05, 0.0, 0.0, 1.0);
}

Look get_look(vec2 uv) {
	if (uv.y < WALL_SHARE) {
		return get_masonry(vec2(uv.x, uv.y / WALL_SHARE));
	}
	vec2 p = vec2(fract(uv.x) * 4.0, clamp((uv.y - WALL_SHARE) * 4.0, 0.0, 1.0));
	if (p.x < 0.5) {
		return get_banner(vec2(p.x * 2.0, p.y));
	}
	if (p.x < 0.75) {
		return get_iron(p * vec2(4.0, 2.0));
	}
	if (p.x < 1.0) {
		return get_wax(p * vec2(4.0, 2.0));
	}
	if (p.x < 2.0) {
		return get_crack(p - vec2(1.0, 0.0));
	}
	if (p.x < 3.0) {
		return get_bones(p - vec2(2.0, 0.0));
	}
	return get_carpet(p - vec2(3.0, 0.0));
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	Look look = get_look(UV);
	if (layer == 0) {
		COLOR = vec4(to_srgb(look.color), look.cover);
	} else {
		const float STEP = 1.0 / 1024.0;
		float right = get_look(UV + vec2(STEP, 0.0)).height;
		float down = get_look(UV + vec2(0.0, STEP)).height;
		vec2 slope = normalize(vec3(look.height - right, down - look.height, STEP * METERS.x * 1.2)).xy;
		COLOR = vec4(slope * 0.5 + 0.5, look.glow, look.metal);
	}
}
