shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"

uniform int layer;

const float METERS = 7.0;
const vec3 MUD_DARK = vec3(0.020, 0.016, 0.013);
const vec3 MUD_PALE = vec3(0.066, 0.052, 0.039);
const vec3 BARK_DARK = vec3(0.026, 0.020, 0.016);
const vec3 BARK_PALE = vec3(0.142, 0.110, 0.082);
const vec3 STONE_DARK = vec3(0.036, 0.038, 0.040);
const vec3 STONE_PALE = vec3(0.128, 0.128, 0.120);
const vec3 MOSS_DARK = vec3(0.008, 0.011, 0.005);
const vec3 MOSS_PALE = vec3(0.074, 0.084, 0.032);
const vec3 MOSS_DRY = vec3(0.092, 0.078, 0.040);

struct Soil {
	vec3 color;
	float height;
};

Soil get_earth(vec2 uv) {
	float lumps = wrapped_cloud(uv, 16.0, 1.0);
	float fine = wrapped_cloud(uv, 90.0, 5.0);
	vec3 color = mix(MUD_DARK, MUD_PALE, smoothstep(0.25, 0.72, lumps * 0.45 + fine * 0.55));
	return Soil(color, lumps * 0.030 + fine * 0.016);
}

void lay_stones(inout Soil soil, vec2 uv, float cells, float seed, float share) {
	vec2 id;
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 40.0, seed), wrapped_cloud(uv, 40.0, seed + 5.0)) - 0.5) * 0.012;
	vec2 away = get_edges(bent, cells, seed, id);
	float size = mix(0.20, 0.44, hash21(id + 2.0));
	float field = smoothstep(0.44, 0.62, wrapped_cloud(uv, 4.0, seed + 3.0));
	if (hash21(id) < share * field) {
		float inside = min(size - away.x, (away.y - away.x) * 0.5);
		soil.color *= mix(0.45, 1.0, smoothstep(0.0, 0.10, -inside));
		if (inside > 0.0) {
			float dome = smoothstep(0.0, 0.14, inside);
			float grit = wrapped_cloud(uv, 60.0, seed + 9.0);
			soil.color = mix(STONE_DARK, STONE_PALE, hash21(id + 4.0) * 0.7 + 0.15) * mix(0.35, 1.0, dome) * mix(0.55, 1.35, grit);
			soil.color = mix(soil.color, MOSS_PALE * 0.8, smoothstep(0.54, 0.62, wrapped_cloud(uv, 22.0, seed + 13.0)) * 0.8);
			soil.height += 0.010 + dome * 0.32 / cells * METERS * 0.12 + grit * 0.012;
		}
	}
}

void lay_root(inout Soil soil, vec2 uv, vec2 from, vec2 to, float thick, float thin, float seed) {
	float away = stroke(uv, from, to, thick, thin);
	float width = mix(thick, thin, 0.5);
	soil.color *= mix(0.40, 1.0, smoothstep(0.0, 0.055, away));
	if (away < 0.0) {
		float dome = sqrt(clamp(-away / width, 0.0, 1.0));
		vec2 along = normalize(to - from);
		vec2 q = vec2(dot(uv, along), dot(uv, vec2(-along.y, along.x)));
		float grain = wrapped_grain(vec2(q.x * 9.0, q.y * 90.0) + 40.0, 512.0, seed);
		soil.color = mix(BARK_DARK, BARK_PALE, dome * mix(0.25, 1.0, grain));
		soil.height = max(soil.height, 0.028 + dome * width * 0.95 + grain * 0.006);
	}
}

void lay_roots(inout Soil soil, vec2 uv, float cells, float seed, float thick, float share) {
	vec2 cell = floor(uv * cells);
	vec2 sway = vec2(wrapped_cloud(uv, 9.0, seed), wrapped_cloud(uv, 9.0, seed + 7.0)) - 0.5;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			if (hash21(id) > share) {
				continue;
			}
			vec2 q = (uv * cells - place - 0.2 - 0.6 * hash22(id)) * METERS / cells + sway * 0.42;
			float angle = hash21(id + 3.0) * 6.2832;
			vec2 from = vec2(0.0);
			float width = thick * mix(0.65, 1.1, hash21(id + 4.0));
			for (int piece = 0; piece < 5; piece++) {
				float turn = angle + (hash21(id + 11.0 + float(piece)) - 0.5) * 1.5;
				vec2 to = from + vec2(cos(turn), sin(turn)) * METERS / cells * 0.21;
				float next_width = width * 0.72;
				lay_root(soil, q, from, to, width, next_width, seed);
				float fork = turn + (hash21(id + 21.0 + float(piece)) < 0.5 ? 0.9 : -0.9);
				lay_root(soil, q, to, to + vec2(cos(fork), sin(fork)) * METERS / cells * 0.17, next_width * 0.62, 0.004, seed);
				from = to;
				width = next_width;
			}
		}
	}
}

vec3 get_leaf_color(float pick) {
	if (pick < 0.40) {
		return vec3(0.078, 0.054, 0.036);
	}
	if (pick < 0.66) {
		return vec3(0.112, 0.074, 0.044);
	}
	if (pick < 0.84) {
		return vec3(0.050, 0.038, 0.030);
	}
	if (pick < 0.95) {
		return vec3(0.150, 0.118, 0.070);
	}
	return vec3(0.128, 0.052, 0.028);
}

void lay_leaves(inout Soil soil, vec2 uv, float cells, float seed, float share) {
	vec2 cell = floor(uv * cells);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			float heap = wrapped_cloud(mod(place, cells) / cells, 5.0, 3.0);
			if (hash21(id) > share * smoothstep(0.34, 0.58, heap)) {
				continue;
			}
			vec2 q = (uv * cells - place - hash22(id)) * METERS / cells;
			q = turned(hash21(id + 3.0) * 6.28) * q;
			float size = mix(0.075, 0.135, hash21(id + 5.0));
			vec2 r = q / vec2(size, size * mix(0.42, 0.66, hash21(id + 6.0)));
			float lobes = 0.80 + 0.20 * cos(r.x * mix(9.0, 15.0, hash21(id + 9.0)));
			float edge = abs(r.y) - (1.0 - r.x * r.x) * lobes;
			if (abs(r.x) < 1.25) {
				soil.color *= mix(0.62, 1.0, smoothstep(0.0, 0.30, max(edge, abs(r.x) - 1.0)));
			}
			if (abs(r.x) < 1.0 && edge < 0.0) {
				float vein = smoothstep(0.12, 0.0, abs(r.y)) + smoothstep(0.12, 0.0, abs(fract(r.x * 2.5 + abs(r.y) * 1.2) - 0.5)) * 0.4;
				float curl = r.x * r.x * 0.020 + r.y * r.y * 0.016 * sign(hash21(id + 8.0) - 0.4);
				vec3 color = get_leaf_color(hash21(id + 7.0)) * mix(0.60, 1.15, hash21(id + 11.0));
				soil.color = color * mix(1.0, 0.55, clamp(vein, 0.0, 1.0)) * mix(0.70, 1.15, wrapped_grain(uv * 160.0, 160.0, seed)) * mix(0.75, 1.15, r.y * 0.5 + 0.5);
				soil.height += 0.012 + curl - vein * 0.003;
			}
		}
	}
}

void lay_blades(inout Soil soil, vec2 uv, float cells, float seed) {
	vec2 cell = floor(uv * cells);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			vec2 q = (uv * cells - place - hash22(id)) * METERS / cells;
			float lean = wrapped_cloud(mod(place, cells) / cells, 6.0, 9.0) * 12.0 + (hash21(id + 3.0) - 0.5) * 2.6;
			q = turned(lean) * q;
			q.y += q.x * q.x * 6.4 * (hash21(id + 4.0) - 0.5);
			float size = mix(0.08, 0.19, hash21(id + 5.0));
			float away = stroke(q, vec2(-size, 0.0), vec2(size, 0.0), 0.013, 0.004);
			if (away < 0.0) {
				float along = clamp(q.x / size * 0.5 + 0.5, 0.0, 1.0);
				vec3 tip = mix(MOSS_PALE * 1.35, MOSS_DRY * 1.25, step(0.70, hash21(id + 8.0)));
				soil.color = mix(MOSS_PALE * 0.55, tip, along) * mix(0.55, 1.15, hash21(id + 6.0));
				soil.height += 0.012 + along * 0.022;
			}
		}
	}
}

Soil get_litter(vec2 uv) {
	Soil soil = get_earth(uv);
	lay_stones(soil, uv, 24.0, 40.0, 0.70);
	lay_stones(soil, uv, 62.0, 70.0, 0.50);
	lay_leaves(soil, uv, 30.0, 0.0, 0.70);
	lay_leaves(soil, uv, 33.0, 53.0, 0.70);
	lay_roots(soil, uv, 4.0, 300.0, 0.100, 0.62);
	lay_leaves(soil, uv, 27.0, 106.0, 0.55);
	return soil;
}

Soil get_moss(vec2 uv) {
	float lumps = smoothstep(0.30, 0.68, wrapped_cloud(uv, 13.0, 21.0));
	float fine = wrapped_cloud(uv, 120.0, 23.0);
	float tufts = smoothstep(0.34, 0.66, wrapped_cloud(uv, 34.0, 25.0));
	float dry = smoothstep(0.44, 0.62, wrapped_cloud(uv, 5.0, 27.0));
	float depth = clamp(lumps * 0.25 + tufts * 0.55 + fine * 0.50 - 0.18, 0.0, 1.0);
	Soil soil = Soil(mix(MOSS_DARK, mix(MOSS_PALE, MOSS_DRY, dry * 0.8), depth), lumps * 0.030 + tufts * 0.026 + fine * 0.028);
	lay_stones(soil, uv, 20.0, 90.0, 0.75);
	for (int pass = 0; pass < 4; pass++) {
		lay_blades(soil, uv, 38.0 + float(pass) * 3.0, float(pass) * 47.0 + 11.0);
	}
	lay_roots(soil, uv, 3.0, 340.0, 0.105, 0.48);
	lay_leaves(soil, uv, 25.0, 700.0, 0.75);
	return soil;
}

Soil get_soil(vec2 uv, bool is_moss) {
	if (is_moss) {
		return get_moss(uv);
	}
	return get_litter(uv);
}

vec2 get_slope(vec2 uv, bool is_moss) {
	const float STEP = 1.0 / 1024.0;
	float here = get_soil(uv, is_moss).height;
	float right = get_soil(uv + vec2(STEP, 0.0), is_moss).height;
	float down = get_soil(uv + vec2(0.0, STEP), is_moss).height;
	return normalize(vec3(here - right, here - down, STEP * METERS * 1.1)).xy * 0.5 + 0.5;
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	if (layer == 2) {
		COLOR = vec4(get_slope(UV, false), get_slope(UV, true));
	} else {
		Soil soil = get_soil(UV, layer == 1);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * (layer == 1 ? 8.0 : 9.0), 0.0, 1.0));
	}
}
