shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"

uniform int layer;

const float METERS = 7.0;
const vec3 CRUST_DARK = vec3(0.026, 0.025, 0.029);
const vec3 CRUST_PALE = vec3(0.075, 0.070, 0.078);
const vec3 ASH_DARK = vec3(0.042, 0.040, 0.042);
const vec3 ASH_PALE = vec3(0.100, 0.095, 0.095);

struct Soil {
	vec3 color;
	float height;
};

vec2 get_edges(vec2 uv, float cells, float seed, out vec2 nearest) {
	vec2 cell = floor(uv * cells);
	float first = 9.0;
	float second = 9.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			float away = length(uv * cells - place - 0.1 - 0.8 * hash22(id));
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

Soil get_crust(vec2 uv) {
	float grit = wrapped_cloud(uv, 110.0, 3.0);
	float worn = wrapped_cloud(uv, 12.0, 5.0);
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 16.0, 31.0), wrapped_cloud(uv, 16.0, 37.0)) - 0.5) * 0.05;
	vec2 id;
	vec2 big = get_edges(bent, 7.0, 20.0, id);
	vec2 small_id;
	vec2 small = get_edges(bent, 21.0, 60.0, small_id);
	float gap = big.y - big.x;
	float body = smoothstep(0.03, 0.13, gap);
	float hairline = smoothstep(0.05, 0.0, small.y - small.x) * smoothstep(0.40, 0.60, worn);
	float curl = smoothstep(0.34, 0.08, gap) * body;
	float ripples = 0.5 + 0.5 * sin(wrapped_cloud(uv, 9.0, 13.0) * 46.0 + hash21(id) * 6.0);
	float height = body * (0.050 + hash21(id + 1.0) * 0.025) + curl * 0.018 + grit * 0.010 + ripples * 0.006 - hairline * 0.018;
	vec3 color = mix(CRUST_DARK, CRUST_PALE, clamp(hash21(id + 3.0) * 0.45 + worn * 0.7 - 0.12, 0.0, 1.0));
	color *= mix(0.6, 1.3, grit) * mix(0.88, 1.1, ripples) * mix(1.0, 0.45, hairline);
	color += vec3(0.034, 0.032, 0.036) * curl * worn;
	return Soil(mix(CRUST_DARK * 0.35, color, body), height);
}

Soil get_ash(vec2 uv) {
	float dunes = wrapped_cloud(uv, 5.0, 41.0);
	float fine = wrapped_cloud(uv, 120.0, 43.0);
	float ripples = 0.5 + 0.5 * sin((uv.y * 34.0 + wrapped_cloud(uv, 6.0, 45.0) * 5.0) * 6.2831853);
	Soil soil = Soil(mix(ASH_DARK, ASH_PALE, clamp(dunes * 0.8 + ripples * 0.22 + fine * 0.35 - 0.25, 0.0, 1.0)), 0.03 + dunes * 0.05 + ripples * 0.010 + fine * 0.010);
	for (int pass = 0; pass < 3; pass++) {
		float cells = 17.0 + float(pass) * 14.0;
		vec2 id;
		vec2 away = get_edges(uv, cells, 80.0 + float(pass) * 37.0, id);
		float reach = (away.y - away.x) - mix(0.2, 0.5, hash21(id + 2.0));
		if (hash21(id) < 0.22 && reach > 0.0 && away.x < 0.4) {
			float top = smoothstep(0.0, 0.12, reach);
			soil.height += top * 0.030;
			soil.color = mix(CRUST_DARK, CRUST_PALE, hash21(id + 5.0)) * mix(0.6, 1.2, fine) * mix(0.6, 1.1, top);
		}
	}
	return soil;
}

float get_height(vec2 uv, bool is_ash) {
	return is_ash ? get_ash(uv).height : get_crust(uv).height;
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
		Soil soil = get_crust(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else if (layer == 1) {
		Soil soil = get_ash(UV);
		COLOR = vec4(to_srgb(soil.color), clamp(soil.height * 9.0, 0.0, 1.0));
	} else {
		COLOR = vec4(get_slope(UV, false), get_slope(UV, true));
	}
}
