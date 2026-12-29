shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"

const vec3 DEEP = vec3(0.004, 0.009, 0.014);
const vec3 CLEAR = vec3(0.015, 0.036, 0.048);
const vec3 CRACK = vec3(0.150, 0.190, 0.210);
const vec3 BUBBLE = vec3(0.060, 0.090, 0.105);

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

float get_cracks(vec2 uv, float cells, float seed, float width) {
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 8.0, seed), wrapped_cloud(uv, 8.0, seed + 6.0)) - 0.5) * 0.09;
	vec2 id;
	vec2 away = get_edges(bent, cells, seed, id);
	return smoothstep(width, 0.0, away.y - away.x);
}

void fragment() {
	float depth = wrapped_cloud(UV, 4.0, 3.0);
	float cloudy = wrapped_cloud(UV, 14.0, 9.0);
	float broken = smoothstep(0.40, 0.58, wrapped_cloud(UV, 6.0, 45.0));
	float wide = get_cracks(UV, 3.0, 21.0, 0.022) * broken;
	float halo = get_cracks(UV, 3.0, 21.0, 0.13) * broken;
	float fine = get_cracks(UV, 13.0, 55.0, 0.050) * smoothstep(0.46, 0.62, wrapped_cloud(UV, 5.0, 77.0));
	vec3 color = mix(DEEP, CLEAR, smoothstep(0.32, 0.68, depth * 0.7 + cloudy * 0.3));
	color = mix(color, CRACK * 0.32, halo * halo * 0.55 * mix(0.4, 1.3, cloudy));
	color = mix(color, CRACK, max(wide * mix(0.35, 1.0, wrapped_cloud(UV, 26.0, 31.0)), fine * 0.40));
	vec2 id;
	vec2 away = get_edges(UV, 34.0, 120.0, id);
	float size = mix(0.10, 0.30, hash21(id + 4.0));
	float is_bubble = step(hash21(id), 0.30) * smoothstep(0.50, 0.58, wrapped_cloud(UV, 6.0, 99.0));
	color = mix(color, BUBBLE, is_bubble * smoothstep(size, size * 0.4, away.x) * 0.7);
	COLOR = vec4(to_srgb(color), max(wide, fine * 0.6));
}
