shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"

uniform int layer;

const float METERS = 7.0;
const vec3 SNOW_DARK = vec3(0.070, 0.080, 0.096);
const vec3 SNOW_PALE = vec3(0.180, 0.196, 0.218);
const vec3 DIRT = vec3(0.052, 0.043, 0.034);
const vec3 EARTH_DARK = vec3(0.022, 0.021, 0.021);
const vec3 EARTH_PALE = vec3(0.066, 0.060, 0.056);
const vec3 STONE_PALE = vec3(0.094, 0.096, 0.104);
const vec3 GRASS_DARK = vec3(0.038, 0.029, 0.017);
const vec3 GRASS_PALE = vec3(0.112, 0.090, 0.056);

struct Soil {
	vec3 color;
	float height;
};

float get_ridges(vec2 uv) {
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 5.0, 61.0), wrapped_cloud(uv, 5.0, 67.0)) - 0.5) * 0.10;
	float ridge = wrapped_cloud(vec2(bent.y * 4.0 + bent.x, bent.x - bent.y), 3.0, 11.0);
	return smoothstep(0.30, 0.72, ridge);
}

Soil get_snow(vec2 uv) {
	float grit = wrapped_cloud(uv, 130.0, 3.0);
	float worn = wrapped_cloud(uv, 7.0, 5.0);
	float ridge = get_ridges(uv);
	float crust = wrapped_cloud(uv, 34.0, 7.0);
	Soil soil = Soil(mix(SNOW_DARK, SNOW_PALE, clamp(ridge * 0.75 + crust * 0.35 - 0.08, 0.0, 1.0)), 0.040 + ridge * 0.045 + crust * 0.014 + grit * 0.004);
	soil.color *= mix(0.86, 1.10, grit);
	float dirty = smoothstep(0.50, 0.68, worn) * (1.0 - ridge * 0.7);
	soil.color = mix(soil.color, DIRT, dirty * 0.55);
	vec2 id;
	vec2 away = get_edges(uv, 30.0, 90.0, id);
	float reach = (away.y - away.x) - mix(0.30, 0.60, hash21(id + 2.0));
	if (hash21(id) < 0.30 * smoothstep(0.52, 0.66, worn) && reach > 0.0 && away.x < 0.35) {
		float top = smoothstep(0.0, 0.14, reach);
		soil.height += top * 0.028;
		soil.color = mix(EARTH_DARK, STONE_PALE, hash21(id + 6.0)) * mix(0.6, 1.2, grit) * mix(0.5, 1.1, top);
	}
	return soil;
}

void lay_grass(inout Soil soil, vec2 uv) {
	for (int pass = 0; pass < 3; pass++) {
		float cells = 15.0 + float(pass) * 5.0;
		vec2 base = floor(uv * cells);
		for (int x = -1; x <= 1; x++) {
			for (int y = -1; y <= 1; y++) {
				vec2 cell = base + vec2(float(x), float(y));
				vec2 id = mod(cell, cells) + float(pass) * 40.0;
				if (hash21(id + 9.0) > 0.62) {
					continue;
				}
				vec2 root = cell + hash22(id) * 0.8 + 0.1;
				for (int blade = 0; blade < 5; blade++) {
					float lean = 0.55 + (hash21(id + float(blade) * 3.1) - 0.5) * 1.1;
					vec2 tip = root + vec2(cos(lean), sin(lean)) * mix(0.45, 0.95, hash21(id + float(blade) * 5.7));
					float away = stroke(uv * cells, root, tip, 0.036, 0.008);
					if (away < 0.0) {
						soil.color = mix(GRASS_DARK, GRASS_PALE, hash21(id + float(blade) * 7.3));
						soil.height = 0.050 + 0.008 * float(pass);
					}
				}
			}
		}
	}
}

Soil get_barren(vec2 uv) {
	float grit = wrapped_cloud(uv, 110.0, 43.0);
	float worn = wrapped_cloud(uv, 8.0, 41.0);
	Soil soil = Soil(mix(EARTH_DARK, EARTH_PALE, worn) * mix(0.6, 1.3, grit), 0.016 + worn * 0.02 + grit * 0.010);
	for (int pass = 0; pass < 2; pass++) {
		vec2 id;
		vec2 away = get_edges(uv + float(pass) * 0.37, 26.0 - float(pass) * 14.0, 80.0 + float(pass) * 37.0, id);
		float reach = (away.y - away.x) - mix(0.10, 0.34, hash21(id + 2.0));
		if (hash21(id) < 0.42 && reach > 0.0) {
			float top = smoothstep(0.0, 0.16, reach);
			soil.height = 0.026 + float(pass) * 0.014 + top * 0.026 + grit * 0.006;
			soil.color = mix(EARTH_PALE, STONE_PALE, hash21(id + 5.0)) * mix(0.65, 1.2, grit) * mix(0.5, 1.05, top);
		}
	}
	lay_grass(soil, uv);
	float lying = smoothstep(0.56, 0.68, wrapped_cloud(uv, 18.0, 71.0) + (0.045 - soil.height) * 2.5);
	soil.color = mix(soil.color, SNOW_PALE * mix(0.6, 1.0, grit), lying * 0.8);
	return soil;
}

float get_height(vec2 uv, bool is_barren) {
	return is_barren ? get_barren(uv).height : get_snow(uv).height;
}

vec2 get_slope(vec2 uv, bool is_barren) {
	const float STEP = 1.0 / 1024.0;
	float here = get_height(uv, is_barren);
	float right = get_height(uv + vec2(STEP, 0.0), is_barren);
	float down = get_height(uv + vec2(0.0, STEP), is_barren);
	return normalize(vec3(here - right, here - down, STEP * METERS * 1.1)).xy * 0.5 + 0.5;
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	if (layer == 0) {
		Soil soil = get_snow(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else if (layer == 1) {
		Soil soil = get_barren(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else {
		COLOR = vec4(get_slope(UV, false), get_slope(UV, true));
	}
}
