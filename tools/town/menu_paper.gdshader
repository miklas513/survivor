shader_type canvas_item;

#include "town_noise.gdshaderinc"

uniform vec2 size = vec2(560.0, 150.0);
uniform float seed_value = 1.0;
uniform float raggedness = 5.0;
uniform vec3 paper : source_color = vec3(0.87, 0.78, 0.6);
uniform vec3 stain : source_color = vec3(0.36, 0.24, 0.13);
uniform vec2 inset = vec2(7.0, 6.0);
uniform bool is_pinned = true;

float noise_at(vec2 p, float zoom) {
	return fbm(vec3(p * zoom, seed_value * 13.7));
}

float inside(vec2 p) {
	vec2 from_edge = min(p, size - p) - inset;
	float corner = length(max(vec2(9.0) - from_edge, 0.0)) - 9.0;
	float nearest = -corner + max(min(from_edge.x, from_edge.y) - 9.0, 0.0);
	float wide = noise_at(p, 0.022) - 0.48;
	float fine = noise_at(p, 0.16) - 0.48;
	return nearest + wide * raggedness * 2.4 + fine * raggedness;
}

float height(vec2 p) {
	float crease_x = abs(p.x - size.x * (0.36 + 0.2 * hash31(vec3(seed_value, 3.0, 1.0))) + (noise_at(p, 0.03) - 0.5) * 6.0);
	float crease_y = abs(p.y - size.y * 0.52 + (noise_at(p, 0.03) - 0.5) * 5.0);
	float folds = exp(-crease_x * 0.9) + exp(-crease_y * 0.9);
	return noise_at(p, 0.014) * 4.0 + noise_at(p, 0.09) * 1.6 + noise_at(p, 0.5) * 0.35 - folds * 0.45;
}

vec4 pin(vec2 p) {
	vec2 from_pin = vec2(min(p.x, size.x - p.x) - 17.0, p.y - 15.0);
	float distance_to_pin = length(from_pin);
	float head = smoothstep(4.4, 3.6, distance_to_pin);
	float dent = smoothstep(9.0, 3.0, length(from_pin - vec2(1.2, 2.2))) * 0.6;
	vec2 lit = (p.x < size.x * 0.5 ? from_pin : from_pin * vec2(-1.0, 1.0)) + vec2(1.4, 1.6);
	vec3 iron = vec3(0.12, 0.11, 0.105) + vec3(0.5, 0.45, 0.38) * smoothstep(2.6, 0.2, length(lit));
	return vec4(iron * head, max(head, dent));
}

void fragment() {
	vec2 p = UV * size;
	float edge = inside(p);
	float cover = smoothstep(-0.4, 0.5, edge);
	float shadow = smoothstep(-5.0, 4.0, inside(p - vec2(2.0, 4.5))) * 0.55;

	vec2 slope = vec2(height(p + vec2(1.0, 0.0)) - height(p), height(p + vec2(0.0, 1.0)) - height(p));
	float shade = 1.0 + dot(slope, vec2(-0.55, -0.85)) * 0.3;

	float blotch = noise_at(p + 40.0, 0.011);
	float fibres = fbm(vec3(p.x * 0.05, p.y * 0.7, seed_value * 5.0)) * 0.6 + noise_at(p, 0.75) * 0.4;
	vec3 color = paper * (0.88 + 0.16 * noise_at(p, 0.02)) * (0.86 + fibres * 0.28);
	color = mix(color, stain, smoothstep(0.52, 0.78, blotch) * 0.22);
	float ring = abs(length(p - size * vec2(0.82, 0.38)) - 24.0 - noise_at(p, 0.05) * 3.0);
	color = mix(color, stain, smoothstep(2.2, 0.0, ring) * 0.16 * step(0.5, fract(seed_value * 0.5)));
	float speck = smoothstep(0.74, 0.8, value_noise(vec3(p * 0.9, seed_value)));
	color = mix(color, stain, speck * 0.12);
	float burn = smoothstep(17.0, 0.0, edge + (noise_at(p, 0.06) - 0.5) * 14.0);
	color = mix(color, stain * 0.75, burn * 0.72);
	color *= shade;
	color = mix(color, color * 1.4 + 0.05, smoothstep(1.6, 0.4, edge) * 0.35);

	vec4 nail = is_pinned ? pin(p) : vec4(0.0);
	color = color * (1.0 - nail.a) + nail.rgb;

	COLOR = vec4(mix(vec3(0.01, 0.008, 0.006), color, cover), max(cover, shadow));
}
