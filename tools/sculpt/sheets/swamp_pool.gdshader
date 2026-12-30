shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"

float get_ruts(vec2 uv) {
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 4.0, 61.0), wrapped_cloud(uv, 4.0, 67.0)) - 0.5) * 0.16;
	float folds = 0.5 + 0.5 * sin((bent.x * 2.0 + bent.y * 5.0) * 6.2831853 + wrapped_cloud(uv, 7.0, 13.0) * 22.0);
	return pow(folds, 1.6);
}

float get_prints(vec2 uv) {
	const float CELLS = 9.0;
	float deep = 0.0;
	vec2 cell = floor(uv * CELLS);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, CELLS) + 300.0;
			vec2 q = turned(hash21(id + 3.0) * 6.28) * (uv * CELLS - place - 0.2 - 0.6 * hash22(id));
			float away = length(q / vec2(0.34, 0.17));
			deep = max(deep, step(hash21(id), 0.22) * (smoothstep(1.0, 0.55, away) - smoothstep(0.5, 0.0, abs(away - 1.15)) * 0.15));
		}
	}
	return deep;
}

float get_foam(vec2 uv, float cells, float seed) {
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 7.0, seed), wrapped_cloud(uv, 7.0, seed + 6.0)) - 0.5) * 0.10;
	vec2 id;
	vec2 away = get_edges(bent, cells, seed, id);
	return smoothstep(mix(0.10, 0.34, hash21(id)), 0.0, away.y - away.x);
}

void fragment() {
	float ruts = get_ruts(UV);
	float lumps = wrapped_cloud(UV, 13.0, 5.0);
	float grit = wrapped_cloud(UV, 60.0, 7.0);
	float height = clamp(ruts * 0.30 + lumps * 0.62 + grit * 0.14 - get_prints(UV) * 0.26, 0.0, 1.0);
	float tone = clamp(height * 0.75 + grit * 0.45 - 0.12, 0.0, 1.0);
	float foam = clamp(get_foam(UV, 7.0, 21.0) * 0.8 + get_foam(UV, 19.0, 55.0) * 0.55 * smoothstep(0.42, 0.60, wrapped_cloud(UV, 5.0, 77.0)), 0.0, 1.0);
	COLOR = vec4(tone, height, foam, 0.1 + 0.9 * wrapped_cloud(UV, 6.0, 91.0));
}
