shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"

uniform int layer;

const float METERS = 7.0;
const vec3 EARTH_DARK = vec3(0.034, 0.024, 0.016);
const vec3 EARTH_PALE = vec3(0.084, 0.058, 0.037);
const vec3 GRAVEL_DARK = vec3(0.040, 0.030, 0.022);
const vec3 GRAVEL_PALE = vec3(0.105, 0.080, 0.058);
const vec3 COAL = vec3(0.016, 0.015, 0.016);

struct Soil {
	vec3 color;
	float height;
};

Soil get_earth(vec2 uv) {
	float grit = wrapped_cloud(uv, 120.0, 3.0);
	float worn = wrapped_cloud(uv, 9.0, 5.0);
	float lumps = wrapped_cloud(uv, 26.0, 7.0);
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 16.0, 31.0), wrapped_cloud(uv, 16.0, 37.0)) - 0.5) * 0.04;
	vec2 id;
	vec2 dry = get_edges(bent, 15.0, 20.0, id);
	float split = smoothstep(0.07, 0.0, dry.y - dry.x) * smoothstep(0.50, 0.66, worn);
	Soil soil = Soil(mix(EARTH_DARK, EARTH_PALE, clamp(worn * 0.75 + lumps * 0.5 - 0.2, 0.0, 1.0)) * mix(0.62, 1.3, grit), 0.045 + lumps * 0.030 + worn * 0.016 + grit * 0.010 - split * 0.030);
	soil.color *= 1.0 - split * 0.55;
	for (int pass = 0; pass < 2; pass++) {
		float cells = 24.0 + float(pass) * 22.0;
		vec2 away = get_edges(uv, cells, 90.0 + float(pass) * 37.0, id);
		float reach = (away.y - away.x) - mix(0.25, 0.55, hash21(id + 2.0));
		if (hash21(id) < 0.16 && reach > 0.0 && away.x < 0.4) {
			float top = smoothstep(0.0, 0.14, reach);
			soil.height += top * 0.024;
			soil.color = mix(COAL, GRAVEL_PALE, step(0.45, hash21(id + 5.0)) * hash21(id + 6.0)) * mix(0.6, 1.2, grit) * mix(0.5, 1.1, top);
		}
	}
	return soil;
}

Soil get_gravel(vec2 uv) {
	float grit = wrapped_cloud(uv, 110.0, 43.0);
	float worn = wrapped_cloud(uv, 8.0, 41.0);
	Soil soil = Soil(EARTH_DARK * mix(0.5, 1.2, grit), 0.012 + grit * 0.010);
	for (int pass = 0; pass < 3; pass++) {
		float cells = 42.0 - float(pass) * 13.0;
		vec2 id;
		vec2 away = get_edges(uv + float(pass) * 0.37, cells, 80.0 + float(pass) * 37.0, id);
		float share = pass == 0 ? 0.95 : 0.45;
		float reach = (away.y - away.x) - mix(0.08, 0.30, hash21(id + 2.0));
		if (hash21(id) < share && reach > 0.0) {
			float top = smoothstep(0.0, 0.22, reach);
			soil.height = 0.020 + float(pass) * 0.012 + top * (0.024 + 0.014 * float(pass)) + grit * 0.008;
			vec3 stone = mix(GRAVEL_DARK, GRAVEL_PALE, clamp(hash21(id + 5.0) * 0.8 + worn * 0.4 - 0.15, 0.0, 1.0));
			stone = mix(stone, COAL, step(0.82, hash21(id + 8.0)));
			soil.color = stone * mix(0.65, 1.25, grit) * mix(0.62, 1.05, top);
		}
	}
	return soil;
}

float get_height(vec2 uv, bool is_gravel) {
	return is_gravel ? get_gravel(uv).height : get_earth(uv).height;
}

vec2 get_slope(vec2 uv, bool is_gravel) {
	const float STEP = 1.0 / 1024.0;
	float here = get_height(uv, is_gravel);
	float right = get_height(uv + vec2(STEP, 0.0), is_gravel);
	float down = get_height(uv + vec2(0.0, STEP), is_gravel);
	return normalize(vec3(here - right, here - down, STEP * METERS * 1.1)).xy * 0.5 + 0.5;
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	if (layer == 0) {
		Soil soil = get_earth(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else if (layer == 1) {
		Soil soil = get_gravel(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else {
		COLOR = vec4(get_slope(UV, false), get_slope(UV, true));
	}
}
