shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "sheet_cells.gdshaderinc"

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
const vec3 EMBER = vec3(0.420, 0.095, 0.022);
const int JOINTS = 7;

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

float get_joint(int row) {
	return 0.5 + (hash21(vec2(float(row), 5.0)) - 0.5) * 0.44;
}

Look get_breach(vec2 p) {
	vec2 q = p + (vec2(wrapped_cloud(p, 14.0, 91.0), wrapped_cloud(p, 14.0, 97.0)) - 0.5) * 0.060;
	float gap = 9.0;
	float hole = 9.0;
	for (int row = 0; row < JOINTS; row++) {
		float top = 0.04 + 0.92 * float(row) / float(JOINTS);
		float bottom = 0.04 + 0.92 * float(row + 1) / float(JOINTS);
		vec2 from = vec2(get_joint(row), top);
		vec2 to = vec2(get_joint(row + 1), bottom);
		vec2 bend = vec2(from.x + (hash21(vec2(float(row), 6.0)) - 0.5) * 0.05, bottom);
		float width = mix(0.014, 0.040, hash21(vec2(float(row), 7.0))) * smoothstep(0.0, 0.25, bottom);
		gap = min(gap, min(stroke(q, from, bend, width * 0.7, width), stroke(q, bend, to, width, width * 0.6)));
		float reach = (hash21(vec2(float(row), 8.0)) - 0.5) * 0.62;
		gap = min(gap, stroke(q, bend, bend + vec2(reach, 0.0), width * 0.6, 0.001));
		vec2 stone = abs(q - vec2(from.x + sign(reach) * 0.06, (top + bottom) * 0.5)) - vec2(0.120, 0.062);
		if (row == 1 || row == 4) {
			hole = min(hole, max(stone.x, stone.y));
		}
	}
	float grit = wrapped_cloud(p, 40.0, 95.0);
	float away = min(gap, hole) + (grit - 0.5) * 0.022;
	float inside = smoothstep(0.000, -0.006, away);
	float embers = smoothstep(0.40, 0.62, wrapped_cloud(p, 9.0, 99.0));
	float ember = max(smoothstep(-0.010, -0.055, hole + (grit - 0.5) * 0.06), smoothstep(-0.010, -0.034, gap)) * embers;
	vec3 chipped = STONE_PALE * mix(0.5, 1.5, grit);
	vec3 depth = mix(vec3(0.008, 0.006, 0.006), EMBER, ember);
	return Look(mix(chipped, depth, inside), (1.0 - inside) * 0.03, ember, 0.0, step(away, 0.014));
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
		return get_breach(p - vec2(1.0, 0.0));
	}
	if (p.x < 3.0) {
		return get_bones(p - vec2(2.0, 0.0));
	}
	return get_carpet(p - vec2(3.0, 0.0));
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
