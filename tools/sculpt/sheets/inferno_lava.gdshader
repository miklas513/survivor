shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"

float get_seam(vec2 uv, float cells, float seed, float wide, out float tone) {
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 7.0, seed), wrapped_cloud(uv, 7.0, seed + 6.0)) - 0.5) * 0.16;
	vec2 id;
	vec2 away = get_edges(bent, cells, seed, id);
	tone = hash21(id + 4.0);
	return smoothstep(wide * mix(0.45, 1.5, tone), 0.0, away.y - away.x);
}

void fragment() {
	float tone;
	float small_tone;
	vec2 drawn = UV * vec2(1.0, 3.0);
	float seams = get_seam(drawn, 4.0, 21.0, 0.22, tone);
	float hairs = get_seam(drawn, 11.0, 55.0, 0.15, small_tone) * smoothstep(0.42, 0.62, wrapped_cloud(UV, 5.0, 77.0));
	float grit = wrapped_cloud(UV, 70.0, 7.0);
	float ropes = 0.5 + 0.5 * sin(wrapped_cloud(UV, 8.0, 13.0) * 44.0 + tone * 6.0);
	float height = clamp((1.0 - seams) * (0.42 + tone * 0.28) + ropes * 0.16 + grit * 0.14 - hairs * 0.2, 0.0, 1.0);
	COLOR = vec4(clamp(tone * 0.5 + grit * 0.5 + ropes * 0.2 - 0.1, 0.0, 1.0), height, clamp(seams + hairs * 0.6, 0.0, 1.0), 0.1 + 0.9 * wrapped_cloud(UV, 5.0, 91.0));
}
