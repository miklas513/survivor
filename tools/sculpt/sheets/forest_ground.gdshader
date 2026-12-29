shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"

uniform int layer;

const float METERS = 7.0;

struct Soil {
	vec3 color;
	float height;
};

Soil get_earth(vec2 uv) {
	float lumps = wrapped_cloud(uv, 14.0, 1.0);
	float fine = wrapped_cloud(uv, 70.0, 5.0);
	vec3 color = mix(vec3(0.026, 0.020, 0.015), vec3(0.088, 0.066, 0.045), smoothstep(0.25, 0.7, lumps * 0.6 + fine * 0.4));
	return Soil(color, lumps * 0.05 + fine * 0.022);
}

Soil add_pebbles(Soil soil, vec2 uv, float cells, float seed) {
	vec2 cell = floor(uv * cells);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			if (hash21(id) > 0.30) {
				continue;
			}
			vec2 q = (uv * cells - place - 0.2 - 0.6 * hash22(id)) * METERS / cells;
			q = turned(hash21(id + 3.0) * 6.28) * q;
			float size = mix(0.018, 0.062, pow(hash21(id + 5.0), 2.0));
			float away = length(q / vec2(size * 1.35, size));
			if (away < 1.0) {
				float dome = sqrt(1.0 - away * away) * size * 0.7;
				soil.height = soil.height + dome;
				soil.color = mix(vec3(0.050, 0.050, 0.052), vec3(0.115, 0.112, 0.105), hash21(id + 9.0)) * mix(0.55, 1.1, wrapped_grain(uv * 160.0, 160.0, seed));
			}
		}
	}
	return soil;
}

vec3 get_leaf_color(float pick) {
	if (pick < 0.30) {
		return vec3(0.082, 0.056, 0.034);
	}
	if (pick < 0.55) {
		return vec3(0.075, 0.050, 0.032);
	}
	if (pick < 0.72) {
		return vec3(0.098, 0.060, 0.032);
	}
	if (pick < 0.88) {
		return vec3(0.080, 0.072, 0.046);
	}
	return vec3(0.055, 0.060, 0.030);
}

Soil add_leaves(Soil soil, vec2 uv, float cells, float seed, float share) {
	vec2 cell = floor(uv * cells);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			float heap = wrapped_cloud(mod(place, cells) / cells, 5.0, 3.0);
			if (hash21(id) > share * smoothstep(0.30, 0.62, heap)) {
				continue;
			}
			vec2 q = (uv * cells - place - hash22(id)) * METERS / cells;
			q = turned(hash21(id + 3.0) * 6.28) * q;
			float size = mix(0.055, 0.105, hash21(id + 5.0));
			vec2 r = q / vec2(size, size * mix(0.38, 0.62, hash21(id + 6.0)));
			float edge = abs(r.y) - (1.0 - r.x * r.x) * (0.86 + 0.14 * cos(r.x * 14.0));
			if (abs(r.x) < 1.0 && edge < 0.0) {
				float vein = smoothstep(0.10, 0.0, abs(r.y)) + smoothstep(0.10, 0.0, abs(fract(r.x * 3.0 + abs(r.y) * 1.2) - 0.5)) * 0.4;
				float curl = r.x * r.x * 0.014 + r.y * r.y * 0.012 * sign(hash21(id + 8.0) - 0.4);
				soil.height += 0.012 + curl - vein * 0.0025;
				vec3 color = get_leaf_color(hash21(id + 7.0)) * mix(0.55, 1.25, hash21(id + 11.0));
				soil.color = color * mix(1.0, 0.70, vein) * mix(0.75, 1.1, wrapped_grain(uv * 120.0, 120.0, seed));
			}
		}
	}
	return soil;
}

Soil add_twigs(Soil soil, vec2 uv, float cells, float seed) {
	vec2 cell = floor(uv * cells);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			if (hash21(id) > 0.45) {
				continue;
			}
			vec2 q = (uv * cells - place - hash22(id)) * METERS / cells;
			q = turned(hash21(id + 3.0) * 6.28) * q;
			q.y += sin(q.x * 14.0 + id.x) * 0.012;
			float size = mix(0.10, 0.28, hash21(id + 5.0));
			float away = min(stroke(q, vec2(-size, 0.0), vec2(size, 0.0), 0.010, 0.005), stroke(q, vec2(0.0), vec2(size * 0.5, 0.09), 0.006, 0.003));
			if (away < 0.0) {
				soil.height += 0.016 + away * -1.2;
				soil.color = vec3(0.062, 0.048, 0.036) * mix(0.6, 1.5, wrapped_grain(uv * 200.0, 200.0, seed));
			}
		}
	}
	return soil;
}

Soil add_blades(Soil soil, vec2 uv, float cells, float seed) {
	vec2 cell = floor(uv * cells);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			vec2 q = (uv * cells - place - hash22(id)) * METERS / cells;
			float lean = wrapped_cloud(mod(place, cells) / cells, 6.0, 9.0) * 12.0 + (hash21(id + 3.0) - 0.5) * 2.6;
			q = turned(lean) * q;
			q.y += q.x * q.x * 1.6 * (hash21(id + 4.0) - 0.5) * 4.0;
			float size = mix(0.06, 0.13, hash21(id + 5.0));
			float away = stroke(q, vec2(-size, 0.0), vec2(size, 0.0), 0.0085, 0.002);
			if (away < 0.0) {
				float along = clamp(q.x / size * 0.5 + 0.5, 0.0, 1.0);
				soil.height = max(soil.height, 0.028 + along * 0.034 - away * -0.3);
				vec3 tone = mix(vec3(0.026, 0.036, 0.013), vec3(0.082, 0.098, 0.034), along);
				tone = mix(tone, vec3(0.115, 0.098, 0.045), step(0.86, hash21(id + 8.0)));
				soil.color = tone * mix(0.6, 1.2, hash21(id + 6.0));
			}
		}
	}
	return soil;
}

Soil get_litter(vec2 uv) {
	Soil soil = get_earth(uv);
	soil = add_pebbles(soil, uv, 26.0, 40.0);
	for (int pass = 0; pass < 5; pass++) {
		soil = add_leaves(soil, uv, 44.0 + float(pass) * 3.0, float(pass) * 53.0, 0.85);
	}
	return add_twigs(soil, uv, 13.0, 300.0);
}

Soil get_moss(vec2 uv) {
	float lumps = wrapped_cloud(uv, 18.0, 21.0);
	float fine = wrapped_cloud(uv, 110.0, 23.0);
	vec3 color = mix(vec3(0.018, 0.024, 0.009), vec3(0.058, 0.074, 0.022), smoothstep(0.25, 0.7, lumps * 0.5 + fine * 0.5));
	Soil soil = Soil(color, lumps * 0.05 + fine * 0.03);
	for (int pass = 0; pass < 6; pass++) {
		soil = add_blades(soil, uv, 58.0 + float(pass) * 2.0, float(pass) * 47.0 + 11.0);
	}
	return add_leaves(soil, uv, 30.0, 700.0, 0.22);
}

vec2 get_slope(vec2 uv, bool is_moss) {
	const float STEP = 1.0 / 1024.0;
	float here = is_moss ? get_moss(uv).height : get_litter(uv).height;
	float right = is_moss ? get_moss(uv + vec2(STEP, 0.0)).height : get_litter(uv + vec2(STEP, 0.0)).height;
	float down = is_moss ? get_moss(uv + vec2(0.0, STEP)).height : get_litter(uv + vec2(0.0, STEP)).height;
	vec3 normal = normalize(vec3(here - right, here - down, STEP * METERS * 1.1));
	return normal.xy * 0.5 + 0.5;
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	if (layer == 0) {
		Soil soil = get_litter(UV);
		COLOR = vec4(to_srgb(soil.color * mix(0.55, 1.25, smoothstep(0.02, 0.12, soil.height))), clamp(soil.height * 7.0, 0.0, 1.0));
	} else if (layer == 1) {
		Soil soil = get_moss(UV);
		COLOR = vec4(to_srgb(soil.color * mix(0.5, 1.25, smoothstep(0.02, 0.10, soil.height))), clamp(soil.height * 9.0, 0.0, 1.0));
	} else {
		COLOR = vec4(get_slope(UV, false), get_slope(UV, true));
	}
}
