shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"
#include "sheet_cells.gdshaderinc"

uniform int layer;

const vec2 METERS = vec2(3.2, 2.4);
const float WALL_SHARE = 0.75;
const vec3 ROCK_DARK = vec3(0.050, 0.037, 0.028);
const vec3 ROCK_PALE = vec3(0.180, 0.140, 0.104);
const vec3 TIMBER = vec3(0.150, 0.088, 0.046);
const vec3 ORE = vec3(0.045, 0.135, 0.200);

Look get_rock(vec2 uv) {
	float grit = wrapped_cloud(uv, 56.0, 5.0);
	float worn = wrapped_cloud(uv, 7.0, 7.0);
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 11.0, 31.0), wrapped_cloud(uv, 11.0, 37.0)) - 0.5) * 0.07;
	vec2 id;
	vec2 facet = get_edges(bent, 7.0, 20.0, id);
	vec2 small_id;
	vec2 chip = get_edges(bent, 19.0, 60.0, small_id);
	float gap = smoothstep(0.0, 0.24, facet.y - facet.x);
	float layers = 0.5 + 0.5 * sin((uv.y * 11.0 + wrapped_cloud(uv, 5.0, 9.0) * 1.6) * 6.2831853);
	vec3 color = mix(ROCK_DARK, ROCK_PALE, clamp(hash21(id) * 0.45 + worn * 0.45 + layers * 0.18 - 0.08, 0.0, 1.0));
	color *= mix(0.65, 1.25, grit) * mix(0.86, 1.0, gap) * mix(0.88, 1.08, smoothstep(0.0, 0.08, chip.y - chip.x));
	float height = gap * (0.018 + hash21(id + 1.0) * 0.045) + hash21(small_id) * 0.014 + layers * 0.008 + grit * 0.012;
	return Look(color, height, 0.0, 0.0, 1.0);
}

Look get_timber(vec2 p) {
	float fibre = wrapped_cloud(vec2(p.x, p.y * 0.08), 30.0, 61.0);
	float grime = wrapped_cloud(p * vec2(1.0, 2.0), 7.0, 63.0);
	float split = smoothstep(0.045, 0.0, abs(wrapped_cloud(vec2(p.x, p.y * 0.12), 9.0, 65.0) - 0.5));
	vec3 color = TIMBER * mix(0.35, 1.45, fibre) * mix(0.55, 1.15, grime) * (1.0 - split * 0.65);
	return Look(color, fibre * 0.05 - split * 0.05, 0.0, 0.0, 1.0);
}

Look get_planks(vec2 p) {
	float board = floor(p.x * 5.0);
	vec2 inside = vec2(fract(p.x * 5.0), p.y);
	Look look = get_timber(vec2(inside.x * 0.8 + board * 0.17, p.y + board * 0.23));
	look.color *= mix(0.55, 1.0, hash21(vec2(board, 4.0)));
	float ends = 0.04 + 0.22 * hash21(vec2(board, 8.0)) + 0.04 * wrapped_cloud(vec2(p.x, board), 40.0, 71.0);
	float far = 0.96 - 0.20 * hash21(vec2(board, 9.0)) - 0.04 * wrapped_cloud(vec2(p.x, board + 0.5), 40.0, 73.0);
	float nail = smoothstep(0.05, 0.03, length((vec2(abs(inside.x - 0.5) - 0.25, abs(p.y - 0.5) - 0.24)) * vec2(0.2, 1.0) * 4.0));
	look.color *= 1.0 - nail * 0.8;
	look.cover = step(0.05, inside.x) * step(inside.x, 0.95) * step(ends, p.y) * step(p.y, far) * step(0.12, hash21(vec2(board, 2.0)));
	return look;
}

Look get_ore(vec2 p) {
	float ragged = (wrapped_cloud(p, 9.0, 81.0) - 0.5) * 0.24 + (wrapped_cloud(p, 30.0, 83.0) - 0.5) * 0.07;
	float pocket = length((p - 0.5) * vec2(1.0, 1.25)) + ragged;
	vec2 id;
	vec2 facet = get_edges(vec2(p.x + p.y * 0.18, p.y * 0.62), 9.0, 140.0, id);
	vec2 small_id;
	vec2 chip = get_edges(p, 17.0, 150.0, small_id);
	float gap = smoothstep(0.02, 0.10, facet.y - facet.x);
	float shine = hash21(id + 4.0);
	float haze = wrapped_cloud(p, 14.0, 85.0);
	vec3 crystal = ORE * mix(0.22, 2.0, shine * shine) * mix(0.55, 1.2, haze) * mix(0.6, 1.15, hash21(small_id));
	crystal = mix(crystal, vec3(0.20, 0.29, 0.33), smoothstep(0.16, 0.08, facet.y - facet.x) * gap * shine * 0.6);
	float is_ore = step(0.30, hash21(id + 9.0)) * smoothstep(0.40, 0.34, pocket);
	vec3 matrix = ROCK_DARK * mix(0.25, 0.9, haze);
	vec3 color = mix(matrix, crystal * mix(0.12, 1.0, gap), is_ore);
	color *= mix(1.0, 0.35, smoothstep(0.30, 0.38, pocket) * smoothstep(0.46, 0.40, pocket));
	float height = is_ore * gap * (0.02 + shine * 0.05) + (1.0 - is_ore) * haze * 0.02;
	float spark = is_ore * smoothstep(0.90, 0.97, shine) * smoothstep(0.55, 0.65, haze);
	return Look(color, height, spark * 0.6, is_ore * 0.4, step(pocket, 0.46));
}

Look get_look(vec2 uv) {
	if (uv.y < WALL_SHARE) {
		return get_rock(vec2(uv.x, uv.y / WALL_SHARE));
	}
	vec2 p = vec2(fract(uv.x) * 4.0, clamp((uv.y - WALL_SHARE) * 4.0, 0.0, 1.0));
	if (p.x < 0.5) {
		return get_timber(vec2(p.x * 2.0, p.y));
	}
	if (p.x < 0.75) {
		return get_iron(p * vec2(4.0, 2.0));
	}
	if (p.x < 1.0) {
		return get_wax(p * vec2(4.0, 2.0));
	}
	if (p.x < 2.0) {
		return get_ore(p - vec2(1.0, 0.0));
	}
	if (p.x < 3.0) {
		return get_bones(p - vec2(2.0, 0.0));
	}
	return get_planks(p - vec2(3.0, 0.0));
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
