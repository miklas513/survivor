shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"

uniform int layer;

const float METERS = 7.0;
const float WATER_LINE = 0.027;
const vec3 WATER = vec3(0.0050, 0.0075, 0.0060);
const vec3 PEAT_DARK = vec3(0.020, 0.0165, 0.011);
const vec3 PEAT_PALE = vec3(0.070, 0.058, 0.040);
const vec3 LEAF_DARK = vec3(0.045, 0.032, 0.017);
const vec3 LEAF_PALE = vec3(0.090, 0.070, 0.042);
const vec3 ROOT = vec3(0.066, 0.055, 0.041);
const vec3 MOSS_DARK = vec3(0.017, 0.017, 0.009);
const vec3 MOSS_PALE = vec3(0.060, 0.054, 0.025);
const vec3 SEDGE_DARK = vec3(0.034, 0.029, 0.014);
const vec3 SEDGE_PALE = vec3(0.112, 0.094, 0.050);
const vec3 WEED = vec3(0.058, 0.070, 0.024);

struct Soil {
	vec3 color;
	float height;
};

void flood(inout Soil soil, vec2 uv, float grit) {
	float drowned = smoothstep(WATER_LINE + 0.012, WATER_LINE, soil.height);
	float shore = smoothstep(WATER_LINE + 0.030, WATER_LINE + 0.008, soil.height) * (1.0 - drowned);
	soil.color *= 1.0 - shore * 0.45;
	vec3 deep = mix(WATER, soil.color * 0.22, smoothstep(WATER_LINE - 0.020, WATER_LINE + 0.006, soil.height));
	vec2 id;
	vec2 away = get_edges(uv, 88.0, 150.0, id);
	float floating = step(hash21(id), 0.62 * smoothstep(0.50, 0.62, wrapped_cloud(uv, 9.0, 171.0))) * smoothstep(0.38, 0.28, away.x);
	deep = mix(deep, WEED * mix(0.55, 1.15, hash21(id + 4.0)), floating);
	soil.color = mix(soil.color, deep, drowned);
	soil.height = mix(soil.height, floating * 0.004, drowned);
}

void lay_leaves(inout Soil soil, vec2 uv, float cells, float seed, float share) {
	vec2 cell = floor(uv * cells);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			if (hash21(id) > share * smoothstep(0.34, 0.62, wrapped_cloud(mod(place, cells) / cells, 5.0, seed))) {
				continue;
			}
			vec2 q = turned(hash21(id + 3.0) * 6.28) * (uv * cells - place - hash22(id)) * METERS / cells;
			float size = mix(0.055, 0.110, hash21(id + 5.0));
			vec2 r = q / vec2(size, size * mix(0.24, 0.42, hash21(id + 6.0)));
			if (abs(r.x) < 1.0 && abs(r.y) < 1.0 - r.x * r.x) {
				soil.height += 0.010 + r.x * r.x * 0.010;
				soil.color = mix(LEAF_DARK, LEAF_PALE, hash21(id + 7.0)) * mix(1.0, 0.6, smoothstep(0.16, 0.0, abs(r.y))) * mix(0.55, 1.1, wrapped_grain(uv * 130.0, 130.0, seed));
			}
		}
	}
}

void lay_roots(inout Soil soil, vec2 uv) {
	for (int pass = 0; pass < 2; pass++) {
		float seed = 200.0 + float(pass) * 31.0;
		vec2 bent = uv + (vec2(wrapped_cloud(uv, 6.0, seed), wrapped_cloud(uv, 6.0, seed + 5.0)) - 0.5) * 0.12;
		vec2 id;
		vec2 away = get_edges(bent, 4.0 + float(pass) * 3.0, seed, id);
		float width = mix(0.020, 0.052, wrapped_cloud(uv, 7.0, seed + 9.0)) * smoothstep(0.44, 0.56, wrapped_cloud(uv, 4.0, seed + 13.0));
		float line = (away.y - away.x) - width;
		if (line < 0.0) {
			float dome = sqrt(clamp(-line / width, 0.0, 1.0));
			soil.height = max(soil.height, 0.030 + dome * 0.045);
			soil.color = ROOT * mix(0.35, 1.15, dome) * mix(0.6, 1.2, wrapped_cloud(uv, 60.0, seed + 3.0));
		}
	}
}

Soil get_peat(vec2 uv) {
	float wide = wrapped_cloud(uv, 5.0, 3.0);
	float lumps = wrapped_cloud(uv, 17.0, 5.0);
	float grit = wrapped_cloud(uv, 90.0, 7.0);
	Soil soil;
	soil.height = clamp((wide - 0.36) * 0.17 + (lumps - 0.5) * 0.075 + 0.020, 0.0, 0.1) + grit * 0.010;
	soil.color = mix(PEAT_DARK, PEAT_PALE, clamp(lumps * 0.9 + wide * 0.5 - 0.30, 0.0, 1.0)) * mix(0.62, 1.30, grit);
	lay_leaves(soil, uv, 34.0, 40.0, 0.75);
	lay_leaves(soil, uv, 41.0, 71.0, 0.55);
	lay_roots(soil, uv);
	flood(soil, uv, grit);
	return soil;
}

void lay_sedge(inout Soil soil, vec2 uv) {
	for (int pass = 0; pass < 3; pass++) {
		float cells = 17.0 + float(pass) * 5.0;
		vec2 base = floor(uv * cells);
		for (int x = -1; x <= 1; x++) {
			for (int y = -1; y <= 1; y++) {
				vec2 cell = base + vec2(float(x), float(y));
				vec2 id = mod(cell, cells) + float(pass) * 40.0;
				float dry = wrapped_cloud(mod(cell, cells) / cells, 5.0, 91.0);
				if (hash21(id + 9.0) > 0.75 * smoothstep(0.38, 0.56, dry)) {
					continue;
				}
				vec2 root = cell + hash22(id) * 0.8 + 0.1;
				for (int blade = 0; blade < 6; blade++) {
					float lean = 6.28 * hash21(id + float(blade) * 3.1);
					vec2 tip = root + vec2(cos(lean), sin(lean)) * mix(0.35, 0.85, hash21(id + float(blade) * 5.7));
					if (stroke(uv * cells, root, tip, 0.034, 0.006) < 0.0) {
						soil.color = mix(SEDGE_DARK, SEDGE_PALE, hash21(id + float(blade) * 7.3));
						soil.height = 0.062 + 0.006 * float(pass);
					}
				}
			}
		}
	}
}

Soil get_moss(vec2 uv) {
	float wide = wrapped_cloud(uv, 6.0, 43.0);
	float grit = wrapped_cloud(uv, 100.0, 47.0);
	vec2 id;
	vec2 away = get_edges(uv + (vec2(wrapped_cloud(uv, 12.0, 51.0), wrapped_cloud(uv, 12.0, 57.0)) - 0.5) * 0.05, 19.0, 60.0, id);
	float cushion = sqrt(clamp(1.0 - away.x * 1.15, 0.0, 1.0));
	Soil soil;
	soil.height = clamp((wide - 0.40) * 0.20, -0.02, 0.05) + cushion * 0.042 + grit * 0.012;
	soil.color = mix(MOSS_DARK, MOSS_PALE, clamp(cushion * 0.65 + wide * 0.6 - 0.35, 0.0, 1.0)) * mix(0.55, 1.35, grit);
	soil.color = mix(soil.color, soil.color * vec3(1.35, 0.95, 0.70), step(0.70, hash21(id)));
	lay_sedge(soil, uv);
	flood(soil, uv, grit);
	return soil;
}

float get_height(vec2 uv, bool is_moss) {
	return is_moss ? get_moss(uv).height : get_peat(uv).height;
}

vec2 get_slope(vec2 uv, bool is_moss) {
	const float STEP = 1.0 / 1024.0;
	float here = get_height(uv, is_moss);
	float right = get_height(uv + vec2(STEP, 0.0), is_moss);
	float down = get_height(uv + vec2(0.0, STEP), is_moss);
	return normalize(vec3(here - right, here - down, STEP * METERS * 1.1)).xy * 0.5 + 0.5;
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	if (layer == 0) {
		Soil soil = get_peat(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else if (layer == 1) {
		Soil soil = get_moss(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else {
		COLOR = vec4(get_slope(UV, false), get_slope(UV, true));
	}
}
