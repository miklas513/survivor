shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"

uniform int layer;

const float METERS = 7.0;
const float ROWS = 8.0;
const float COLUMNS = 6.0;
const vec3 STONE_DARK = vec3(0.050, 0.050, 0.060);
const vec3 STONE_PALE = vec3(0.128, 0.124, 0.130);
const vec3 STONE_WARM = vec3(0.105, 0.088, 0.078);
const vec3 DIRT = vec3(0.034, 0.030, 0.029);

struct Soil {
	vec3 color;
	float height;
};

vec2 get_nearest_edges(vec2 uv, float cells, float seed, out vec2 nearest) {
	vec2 cell = floor(uv * cells);
	float first = 9.0;
	float second = 9.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			float away = length(uv * cells - place - 0.15 - 0.7 * hash22(id));
			if (away < first) {
				second = first;
				first = away;
				nearest = id;
			} else {
				second = min(second, away);
			}
		}
	}
	return vec2(first, second);
}

Soil get_slabs(vec2 uv) {
	float grit = wrapped_cloud(uv, 120.0, 3.0);
	float worn = wrapped_cloud(uv, 16.0, 5.0);
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 12.0, 31.0), wrapped_cloud(uv, 12.0, 37.0)) - 0.5) * 0.022;
	float row = floor(bent.y * ROWS);
	float shifted = bent.x * COLUMNS + hash21(vec2(mod(row, ROWS), 4.0)) * 0.9 + mod(row, 2.0) * 0.5;
	float column = floor(shifted);
	vec2 inside = vec2(fract(shifted), fract(bent.y * ROWS));
	vec2 id = vec2(mod(column, COLUMNS), mod(row, ROWS)) + 13.0;
	vec2 size = METERS / vec2(COLUMNS, ROWS);
	float cut = mix(0.35, 0.65, hash21(id + 2.0));
	if (hash21(id) < 0.45) {
		float part = step(cut, inside.x);
		inside.x = part > 0.5 ? (inside.x - cut) / (1.0 - cut) : inside.x / cut;
		size.x *= part > 0.5 ? 1.0 - cut : cut;
		id += part * 31.0;
	}
	vec2 rim = min(inside, 1.0 - inside) * size;
	float edge = min(rim.x, rim.y) - 0.003 - 0.030 * wrapped_cloud(uv, 44.0, 9.0) * hash21(id + 8.0);
	float corner = rim.x + rim.y - mix(0.03, 0.22, pow(hash21(id + 5.0), 3.0));
	edge = min(edge, corner * 0.7);
	vec2 piece;
	vec2 shards = get_nearest_edges(uv, 18.0, 60.0, piece);
	float is_cracked = step(0.62, hash21(id + 6.0));
	float crack = smoothstep(0.045, 0.0, shards.y - shards.x) * is_cracked * smoothstep(0.35, 0.6, worn + 0.08);
	float body = smoothstep(0.0, 0.035, edge);
	vec2 tilt = (hash22(id + 7.0) - 0.5) * 0.035;
	float height = body * (0.055 + hash21(id + 1.0) * 0.022 + dot(inside - 0.5, tilt)) + grit * 0.007 + worn * 0.012;
	height -= crack * 0.028;
	height -= smoothstep(0.62, 0.70, wrapped_cloud(uv, 44.0, 15.0)) * 0.010;
	vec3 stone = mix(STONE_DARK, STONE_PALE, clamp(hash21(id + 3.0) * 0.55 + worn * 0.6 - 0.05, 0.0, 1.0));
	stone = mix(stone, STONE_WARM * (0.6 + worn * 0.7), step(0.72, hash21(id + 4.0)) * 0.7);
	stone *= mix(0.68, 1.22, grit) * mix(0.72, 1.0, smoothstep(0.0, 0.14, edge));
	stone += vec3(0.034, 0.033, 0.034) * smoothstep(0.05, 0.022, edge) * body * worn;
	stone = mix(stone, DIRT, crack * 0.85);
	vec3 dirt = DIRT * mix(0.6, 1.9, grit);
	return Soil(mix(dirt, stone, body), height);
}

Soil get_ruin(vec2 uv) {
	float lumps = wrapped_cloud(uv, 14.0, 41.0);
	float fine = wrapped_cloud(uv, 90.0, 43.0);
	Soil soil = Soil(mix(DIRT * 0.8, vec3(0.062, 0.050, 0.045), smoothstep(0.3, 0.7, lumps * 0.5 + fine * 0.5)), lumps * 0.045 + fine * 0.022);
	for (int pass = 0; pass < 4; pass++) {
		float cells = 15.0 + float(pass) * 11.0;
		float seed = 80.0 + float(pass) * 37.0;
		vec2 id;
		vec2 away = get_nearest_edges(uv, cells, seed, id);
		float reach = (away.y - away.x) - mix(0.12, 0.42, hash21(id + 2.0));
		if (hash21(id) < 0.52 && reach > 0.0 && away.x < 0.45) {
			float top = smoothstep(0.0, 0.10, reach);
			soil.height = max(soil.height, 0.018 + top * mix(0.075, 0.03, float(pass) / 3.0) + fine * 0.012);
			soil.color = mix(STONE_DARK, STONE_PALE, hash21(id + 5.0)) * mix(0.55, 1.15, fine) * mix(0.55, 1.0, top);
		}
	}
	float moss = smoothstep(0.52, 0.66, wrapped_cloud(uv, 20.0, 47.0));
	soil.color = mix(soil.color, vec3(0.040, 0.046, 0.022) * mix(0.5, 1.6, fine), moss * 0.6);
	return soil;
}

float get_height(vec2 uv, bool is_ruin) {
	return is_ruin ? get_ruin(uv).height : get_slabs(uv).height;
}

vec2 get_slope(vec2 uv, bool is_ruin) {
	const float STEP = 1.0 / 1024.0;
	float here = get_height(uv, is_ruin);
	float right = get_height(uv + vec2(STEP, 0.0), is_ruin);
	float down = get_height(uv + vec2(0.0, STEP), is_ruin);
	return normalize(vec3(here - right, here - down, STEP * METERS * 1.1)).xy * 0.5 + 0.5;
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	if (layer == 0) {
		Soil soil = get_slabs(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else if (layer == 1) {
		Soil soil = get_ruin(UV);
		COLOR = vec4(to_srgb(soil.color * mix(0.6, 1.2, smoothstep(0.02, 0.10, soil.height))), clamp(soil.height * 9.0, 0.0, 1.0));
	} else {
		COLOR = vec4(get_slope(UV, false), get_slope(UV, true));
	}
}
