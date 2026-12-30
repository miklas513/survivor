shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"

uniform int layer;

const float METERS = 7.0;
const vec3 BASALT_DARK = vec3(0.013, 0.012, 0.013);
const vec3 BASALT_PALE = vec3(0.056, 0.053, 0.054);
const vec3 ASH_DARK = vec3(0.034, 0.031, 0.030);
const vec3 ASH_PALE = vec3(0.078, 0.071, 0.066);
const vec3 COAL = vec3(0.016, 0.014, 0.015);
const vec3 BONE = vec3(0.230, 0.200, 0.150);

struct Soil {
	vec3 color;
	float height;
};

Soil get_basalt(vec2 uv) {
	float grit = wrapped_cloud(uv, 120.0, 3.0);
	float worn = wrapped_cloud(uv, 6.0, 5.0);
	float dust = wrapped_cloud(uv, 23.0, 9.0);
	float lumps = wrapped_cloud(uv, 34.0, 13.0);
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 9.0, 31.0), wrapped_cloud(uv, 9.0, 37.0)) - 0.5) * 0.10
			+ (vec2(wrapped_cloud(uv, 40.0, 33.0), wrapped_cloud(uv, 40.0, 39.0)) - 0.5) * 0.020;
	vec2 id;
	vec2 away = get_edges(bent, 7.0, 20.0, id);
	vec2 chip_id;
	vec2 chips = get_edges(bent, 25.0, 60.0, chip_id);
	float gap = away.y - away.x;
	float wide = mix(0.02, 0.11, smoothstep(0.35, 0.65, wrapped_cloud(uv, 8.0, 71.0)));
	float deep = smoothstep(wide, wide * 0.3, gap);
	float hairs = smoothstep(0.06, 0.0, chips.y - chips.x) * smoothstep(0.46, 0.62, wrapped_cloud(uv, 7.0, 81.0));
	float ropes = 0.5 + 0.5 * sin(wrapped_cloud(uv, 7.0, 17.0) * 52.0);
	ropes *= smoothstep(0.44, 0.60, wrapped_cloud(uv, 5.0, 19.0));
	float height = 0.036 + hash21(id + 1.0) * 0.010 + lumps * 0.040 + grit * 0.011 + ropes * 0.012 - hairs * 0.016;
	float tone = clamp(worn * 0.55 + lumps * 0.55 + ropes * 0.12 - 0.22 + hash21(id + 3.0) * 0.12, 0.0, 1.0);
	vec3 color = mix(BASALT_DARK, BASALT_PALE, tone) * mix(0.55, 1.35, grit) * mix(1.0, 0.5, hairs);
	color = mix(color, ASH_DARK, smoothstep(0.56, 0.74, dust * 0.65 + worn * 0.45) * 0.7);
	return Soil(mix(color, BASALT_DARK * 0.3, deep), mix(height, 0.004, deep));
}

float get_bits(vec2 uv, float cells, float seed, float share, vec2 shape, out float tone) {
	float cover = 0.0;
	tone = 0.0;
	vec2 cell = floor(uv * cells);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			vec2 q = turned(hash21(id + 3.0) * 6.28) * (uv * cells - place - 0.2 - 0.6 * hash22(id));
			float bump = step(hash21(id), share) * smoothstep(1.0, 0.45, length(q / shape));
			if (bump > cover) {
				cover = bump;
				tone = hash21(id + 9.0);
			}
		}
	}
	return cover;
}

Soil get_ash(vec2 uv) {
	float dunes = wrapped_cloud(uv, 4.0, 41.0);
	float lumps = wrapped_cloud(uv, 17.0, 47.0);
	float fine = wrapped_cloud(uv, 130.0, 43.0);
	vec3 color = mix(ASH_DARK, ASH_PALE, clamp(dunes * 0.75 + lumps * 0.45 + fine * 0.35 - 0.38, 0.0, 1.0));
	Soil soil = Soil(color, 0.028 + dunes * 0.040 + lumps * 0.026 + fine * 0.010);
	float tone;
	float coal = get_bits(uv + (vec2(fine, lumps) - 0.5) * 0.012, 21.0, 300.0, 0.30 * smoothstep(0.42, 0.62, wrapped_cloud(uv, 6.0, 49.0)) + 0.02, vec2(0.36, 0.26), tone);
	soil.color = mix(soil.color, COAL * mix(0.7, 2.4, tone * fine), smoothstep(0.0, 0.5, coal));
	soil.height += coal * 0.022;
	float stick = get_bits(uv, 9.0, 700.0, 0.16, vec2(0.48, 0.045), tone);
	soil.color = mix(soil.color, COAL * 1.6 * mix(0.6, 1.4, fine), smoothstep(0.0, 0.4, stick));
	soil.height += stick * 0.026;
	float chip = get_bits(uv, 11.0, 900.0, 0.10, vec2(0.22, 0.055), tone);
	soil.color = mix(soil.color, BONE * mix(0.55, 1.0, fine), smoothstep(0.0, 0.4, chip));
	soil.height += chip * 0.020;
	return soil;
}

float get_height(vec2 uv, bool is_ash) {
	return is_ash ? get_ash(uv).height : get_basalt(uv).height;
}

vec2 get_slope(vec2 uv, bool is_ash) {
	const float STEP = 1.0 / 1024.0;
	float here = get_height(uv, is_ash);
	float right = get_height(uv + vec2(STEP, 0.0), is_ash);
	float down = get_height(uv + vec2(0.0, STEP), is_ash);
	return normalize(vec3(here - right, here - down, STEP * METERS * 1.1)).xy * 0.5 + 0.5;
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	if (layer == 0) {
		Soil soil = get_basalt(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else if (layer == 1) {
		Soil soil = get_ash(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else {
		COLOR = vec4(get_slope(UV, false), get_slope(UV, true));
	}
}
