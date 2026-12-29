shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "sheet_cells.gdshaderinc"

uniform int layer;

const vec2 METERS = vec2(3.2, 2.4);
const float WALL_SHARE = 0.75;
const vec3 ROCK_DARK = vec3(0.034, 0.036, 0.042);
const vec3 ROCK_PALE = vec3(0.120, 0.124, 0.136);
const vec3 SNOW = vec3(0.250, 0.275, 0.305);
const vec3 STRAW_DARK = vec3(0.046, 0.035, 0.020);
const vec3 STRAW_PALE = vec3(0.200, 0.158, 0.090);
const vec3 WOOD_DARK = vec3(0.028, 0.021, 0.016);
const vec3 WOOD_PALE = vec3(0.120, 0.092, 0.064);

Look get_rock(vec2 uv) {
	float layers = wrapped_cloud(vec2(uv.x * 0.25, uv.y), 24.0, 3.0);
	float grit = wrapped_cloud(uv, 52.0, 5.0);
	float worn = wrapped_cloud(uv, 7.0, 7.0);
	float split = smoothstep(0.05, 0.0, abs(wrapped_cloud(vec2(uv.x * 0.5, uv.y), 10.0, 9.0) - 0.5));
	vec3 color = mix(ROCK_DARK, ROCK_PALE, clamp(layers * 0.8 + worn * 0.5 - 0.25, 0.0, 1.0)) * mix(0.6, 1.25, grit) * (1.0 - split * 0.7);
	float frost = smoothstep(0.52, 0.66, wrapped_cloud(uv, 12.0, 15.0) * 0.7 + layers * 0.3);
	return Look(mix(color, SNOW * mix(0.7, 1.1, grit), frost * 0.75), layers * 0.06 + grit * 0.012 - split * 0.03 + frost * 0.02, 0.0, 0.0, 1.0);
}

Look get_flag(vec2 p) {
	float folds = 0.5 + 0.5 * sin(p.x * 15.0 + sin(p.y * 6.0));
	float grime = wrapped_cloud(p * vec2(1.0, 2.0), 9.0, 61.0);
	vec3 color = vec3(0.120, 0.018, 0.016) * mix(0.4, 1.3, folds) * mix(0.5, 1.3, grime);
	color = mix(color, SNOW, smoothstep(0.56, 0.68, wrapped_cloud(p * vec2(1.0, 2.0), 12.0, 31.0)) * 0.55);
	Look cloth = Look(color, folds * 0.05, 0.0, 0.0, 1.0);
	cloth.cover = step(p.y, 0.90 - 0.35 * wrapped_cloud(vec2(p.x, 0.3), 9.0, 71.0)) * step(wrapped_cloud(p * vec2(1.0, 2.0), 7.0, 81.0), 0.62);
	return cloth;
}

Look get_wood(vec2 p) {
	float grain_line = wrapped_cloud(vec2(p.x * 2.0, p.y * 0.15), 16.0, 141.0);
	return Look(mix(WOOD_DARK, WOOD_PALE, smoothstep(0.3, 0.7, grain_line)), grain_line * 0.05, 0.0, 0.0, 1.0);
}

Look get_grass(vec2 p) {
	p.y = 1.0 - p.y;
	Look look = Look(STRAW_DARK, 0.0, 0.0, 0.0, 0.0);
	for (int blade = 0; blade < 13; blade++) {
		vec2 id = vec2(float(blade), 23.0);
		float spread = hash21(id) - 0.5;
		vec2 root = vec2(0.42 + spread * 0.24, 0.0);
		float tall = mix(0.35, 0.95, hash21(id + 3.0)) * (1.0 - abs(spread) * 0.6);
		vec2 middle = root + vec2(spread * 0.16 + 0.05, tall * 0.60);
		vec2 tip = root + vec2(spread * 1.30 + 0.12 * hash21(id + 5.0), tall * mix(0.75, 1.0, hash21(id + 11.0)));
		if (min(stroke(p, root, middle, 0.020, 0.018), stroke(p, middle, tip, 0.018, 0.006)) < 0.0) {
			look.color = mix(STRAW_DARK, STRAW_PALE, clamp(p.y * 1.1, 0.0, 1.0)) * mix(0.55, 1.25, hash21(id + 7.0));
			look.color = mix(look.color, SNOW, step(0.88, hash21(id + 13.0)) * 0.35);
			look.cover = 1.0;
			look.height = 0.01 * hash21(id + 9.0);
		}
	}
	return look;
}

Look get_wheel(vec2 p) {
	vec2 q = p * 2.0 - 1.0;
	float away = length(q);
	float around = atan(q.y, q.x);
	float line = max(abs(away - 0.82) - 0.085, 0.35 - abs(around - 0.9));
	for (int spoke = 0; spoke < 8; spoke++) {
		float angle = 6.2831853 * float(spoke) / 8.0 + 0.2;
		float reach = spoke == 1 || spoke == 6 ? 0.42 : 0.80;
		line = min(line, stroke(q, vec2(cos(angle), sin(angle)) * 0.1, vec2(cos(angle), sin(angle)) * reach, 0.045, 0.036));
	}
	line = min(line, away - 0.16);
	float grain_line = wrapped_cloud(vec2(away * 3.0, around * 0.2), 12.0, 141.0);
	Look look = Look(mix(WOOD_DARK, WOOD_PALE, grain_line) * mix(0.5, 1.15, smoothstep(0.0, -0.05, line)), smoothstep(0.0, -0.05, line) * 0.06, 0.0, 0.0, step(line, 0.0));
	look.color = mix(look.color, SNOW, smoothstep(0.52, 0.62, wrapped_cloud(p, 14.0, 5.0)) * 0.7);
	return look;
}

Look get_look(vec2 uv) {
	if (uv.y < WALL_SHARE) {
		return get_rock(vec2(uv.x, uv.y / WALL_SHARE));
	}
	vec2 p = vec2(fract(uv.x) * 4.0, clamp((uv.y - WALL_SHARE) * 4.0, 0.0, 1.0));
	if (p.x < 0.5) {
		return get_flag(vec2(p.x * 2.0, p.y));
	}
	if (p.x < 0.75) {
		return get_iron(p * vec2(4.0, 2.0));
	}
	if (p.x < 1.0) {
		return get_wood(p * vec2(4.0, 2.0));
	}
	if (p.x < 2.0) {
		return get_grass(p - vec2(1.0, 0.0));
	}
	if (p.x < 3.0) {
		return get_bones(p - vec2(2.0, 0.0));
	}
	return get_wheel(p - vec2(3.0, 0.0));
}

void fragment() {
	Look look = get_look(UV);
	if (layer == 0) {
		COLOR = vec4(to_srgb(look.color), look.cover);
	} else {
		const float STEP = 1.0 / 1024.0;
		float right = get_look(UV + vec2(STEP, 0.0)).height;
		float down = get_look(UV + vec2(0.0, STEP)).height;
		vec2 slope = normalize(vec3(look.height - right, down - look.height, STEP * METERS.x * 1.2)).xy;
		COLOR = vec4(slope * 0.5 + 0.5, look.glow, look.metal);
	}
}
