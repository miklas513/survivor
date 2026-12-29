shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"

const vec2 CELLS = vec2(4.0, 2.0);

vec4 lay_over(vec4 below, vec3 color, float distance) {
	float cover = smoothstep(0.004, -0.004, distance);
	return vec4(mix(below.rgb, color, cover), max(below.a, cover));
}

vec4 get_spruce(vec2 p) {
	vec4 picture = vec4(0.030, 0.040, 0.022, 0.0);
	for (int twig = 13; twig >= 0; twig--) {
		float side = twig % 2 == 0 ? 1.0 : -1.0;
		float up = 0.06 + float(twig) * 0.060;
		float reach = 0.42 * (1.0 - up * 0.80) * mix(0.85, 1.1, hash21(vec2(float(twig), 2.0)));
		vec2 from = vec2(0.5, up);
		vec2 to = from + vec2(side * reach, reach * 0.62);
		vec2 way = normalize(to - from);
		vec2 across = vec2(-way.y, way.x);
		for (int needle = 0; needle < 14; needle++) {
			float along = (float(needle) + 0.5) / 14.0;
			vec2 root = mix(from, to, along);
			float size = 0.060 * mix(1.0, 0.55, along);
			for (int flank = -1; flank <= 1; flank += 2) {
				vec2 tip = root + normalize(way * 0.9 + across * float(flank)) * size;
				float tone = hash21(vec2(float(needle * 3 + flank), float(twig)));
				vec3 color = mix(vec3(0.020, 0.036, 0.022), vec3(0.062, 0.092, 0.044), tone * 0.7 + along * 0.3);
				picture = lay_over(picture, color, stroke(p, root, tip, 0.0062, 0.0030));
			}
		}
		picture = lay_over(picture, vec3(0.045, 0.032, 0.020), stroke(p, from, to, 0.0062, 0.0030));
	}
	for (int needle = 0; needle < 26; needle++) {
		float up = 0.35 + float(needle) * 0.024;
		float side = needle % 2 == 0 ? 1.0 : -1.0;
		vec2 root = vec2(0.5, up);
		picture = lay_over(picture, vec3(0.052, 0.080, 0.040), stroke(p, root, root + vec2(side * 0.045, 0.045), 0.0062, 0.003));
	}
	return lay_over(picture, vec3(0.055, 0.038, 0.024), stroke(p, vec2(0.5, 0.0), vec2(0.5, 0.93), 0.012, 0.004));
}

vec4 get_fern(vec2 p) {
	vec4 picture = vec4(0.030, 0.046, 0.016, 0.0);
	for (int pair = 0; pair < 24; pair++) {
		float up = 0.10 + float(pair) * 0.036;
		float reach = 0.40 * pow(1.0 - up, 0.65) * smoothstep(0.0, 0.22, up);
		for (int side = -1; side <= 1; side += 2) {
			vec2 from = vec2(0.5, up);
			vec2 to = from + vec2(float(side) * reach, reach * 0.34);
			vec2 middle = mix(from, to, 0.45);
			float tone = hash21(vec2(float(pair), float(side)));
			vec3 color = mix(vec3(0.036, 0.058, 0.018), vec3(0.092, 0.118, 0.036), tone);
			float leaf = min(stroke(p, from, middle, 0.008, 0.018), stroke(p, middle, to, 0.018, 0.002));
			picture = lay_over(picture, color, leaf + 0.005 * cos(p.x * 210.0));
		}
	}
	return lay_over(picture, vec3(0.070, 0.066, 0.030), stroke(p, vec2(0.5, 0.0), vec2(0.5, 0.97), 0.010, 0.003));
}

vec4 get_leaves(vec2 p, vec3 dark, vec3 light, vec3 old, float seed, float leaf_size) {
	vec4 picture = vec4(dark, 0.0);
	for (int twig = 0; twig < 6; twig++) {
		float angle = float(twig) * 1.047 + seed;
		picture = lay_over(picture, vec3(0.040, 0.029, 0.020), stroke(p, vec2(0.5), vec2(0.5) + vec2(cos(angle), sin(angle)) * 0.36, 0.010, 0.004));
	}
	for (int leaf = 0; leaf < 64; leaf++) {
		vec2 id = vec2(float(leaf), seed);
		float angle = hash21(id) * 6.2832;
		float away = sqrt(hash21(id + 5.0)) * 0.40;
		vec2 center = vec2(0.5) + vec2(cos(angle), sin(angle)) * away;
		vec2 q = turned(angle + (hash21(id + 9.0) - 0.5) * 2.4) * (p - center);
		float size = leaf_size * mix(0.75, 1.15, hash21(id + 11.0));
		vec2 r = q / vec2(size, size * 0.52);
		float shape = (abs(r.y) - (1.0 - r.x * r.x) * (0.85 + 0.15 * cos(r.x * 13.0))) * size * 0.5;
		shape = max(shape, (abs(r.x) - 1.0) * size);
		float layer = float(leaf) / 64.0;
		vec3 color = mix(dark, light, clamp(layer * 0.75 + hash21(id + 13.0) * 0.35, 0.0, 1.0));
		color = mix(color, old, step(0.86, hash21(id + 15.0)));
		color *= mix(1.0, 0.62, smoothstep(0.12, 0.0, abs(r.y))) * mix(0.75, 1.1, smoothstep(-0.8, 0.6, r.y));
		picture = lay_over(picture, color, shape);
	}
	return picture;
}

vec4 get_grass(vec2 p, vec3 root_color, vec3 tip_color, float seed) {
	vec4 picture = vec4(mix(root_color, tip_color, 0.4), 0.0);
	for (int blade = 0; blade < 26; blade++) {
		vec2 id = vec2(float(blade), seed);
		float spread = hash21(id) - 0.5;
		vec2 root = vec2(0.5 + spread * 0.34, 0.0);
		float tall = mix(0.45, 0.96, hash21(id + 3.0)) * (1.0 - abs(spread) * 0.5);
		vec2 middle = root + vec2(spread * 0.18, tall * 0.55);
		vec2 tip = root + vec2(spread * 0.52 + (hash21(id + 5.0) - 0.5) * 0.22, tall);
		vec3 color = mix(root_color, tip_color, clamp(p.y * 1.1, 0.0, 1.0)) * mix(0.6, 1.25, hash21(id + 7.0));
		picture = lay_over(picture, color, min(stroke(p, root, middle, 0.014, 0.012), stroke(p, middle, tip, 0.012, 0.002)));
	}
	return picture;
}

vec4 get_bark(vec2 p) {
	vec2 q = p + (wrapped_cloud(p, 4.0, 3.0) - 0.5) * 0.12;
	float groove = abs(wrapped_grain(vec2(q.x * 16.0, q.y * 4.0), 16.0, 8.0) - 0.5) * 2.0;
	float crack = smoothstep(0.0, 0.35, groove);
	vec3 color = mix(vec3(0.016, 0.012, 0.009), vec3(0.100, 0.076, 0.055), crack * mix(0.6, 1.1, wrapped_cloud(p, 24.0, 5.0)));
	float moss = smoothstep(0.52, 0.66, wrapped_cloud(p, 5.0, 14.0));
	return vec4(mix(color, vec3(0.045, 0.062, 0.018) * mix(0.6, 1.5, wrapped_grain(p * 60.0, 60.0, 2.0)), moss), 1.0);
}

vec4 get_trinkets(vec2 p) {
	vec2 half_cell = fract(p * 2.0);
	vec2 which = floor(p * 2.0);
	float away = length(half_cell - 0.5);
	if (which.y < 0.5) {
		vec3 berry = mix(vec3(0.62, 0.035, 0.05), vec3(0.16, 0.008, 0.02), smoothstep(0.0, 0.5, away));
		return vec4(which.x < 0.5 ? berry : vec3(0.21, 0.16, 0.10) * mix(0.6, 1.2, wrapped_grain(p * 30.0, 30.0, 3.0)), 1.0);
	}
	vec3 cap = mix(vec3(0.115, 0.070, 0.045), vec3(0.04, 0.024, 0.016), smoothstep(0.1, 0.5, away));
	return vec4(which.x < 0.5 ? cap : vec3(0.075, 0.075, 0.075) * mix(0.6, 1.3, wrapped_cloud(p, 12.0, 4.0)), 1.0);
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	vec2 cell = floor(UV * CELLS);
	vec2 p = fract(UV * CELLS);
	p.y = 1.0 - p.y;
	p = (p - 0.5) * 1.04 + 0.5;
	int kind = int(cell.x + cell.y * CELLS.x);
	vec4 picture;
	if (kind == 0) {
		picture = get_spruce(p);
	} else if (kind == 1) {
		picture = get_fern(p);
	} else if (kind == 2) {
		picture = get_leaves(p, vec3(0.018, 0.026, 0.010), vec3(0.078, 0.092, 0.030), vec3(0.150, 0.080, 0.026), 3.0, 0.105);
	} else if (kind == 3) {
		picture = get_grass(p, vec3(0.022, 0.028, 0.011), vec3(0.098, 0.112, 0.040), 5.0);
	} else if (kind == 4) {
		picture = get_leaves(p, vec3(0.014, 0.022, 0.010), vec3(0.052, 0.072, 0.026), vec3(0.110, 0.030, 0.020), 8.0, 0.085);
	} else if (kind == 5) {
		picture = get_bark(p);
	} else if (kind == 6) {
		picture = get_grass(p, vec3(0.034, 0.028, 0.015), vec3(0.165, 0.130, 0.066), 23.0);
	} else {
		picture = get_trinkets(p);
	}
	COLOR = vec4(to_srgb(picture.rgb), picture.a);
}
