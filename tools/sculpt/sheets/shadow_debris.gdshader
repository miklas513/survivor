shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "sheet_cells.gdshaderinc"

uniform int layer;

const vec2 METERS = vec2(3.2, 2.4);
const float WALL_SHARE = 0.75;
const vec3 SLATE_DARK = vec3(0.045, 0.043, 0.050);
const vec3 SLATE_PALE = vec3(0.150, 0.144, 0.150);
const vec3 SOUL = vec3(0.62, 0.20, 1.0);

Look get_slate(vec2 uv) {
	float layers = wrapped_cloud(vec2(uv.x * 0.25, uv.y), 28.0, 3.0);
	float grit = wrapped_cloud(uv, 52.0, 5.0);
	float worn = wrapped_cloud(uv, 7.0, 7.0);
	float split = smoothstep(0.05, 0.0, abs(wrapped_cloud(vec2(uv.x * 0.5, uv.y), 10.0, 9.0) - 0.5));
	vec3 color = mix(SLATE_DARK, SLATE_PALE, clamp(layers * 0.8 + worn * 0.5 - 0.25, 0.0, 1.0)) * mix(0.6, 1.25, grit);
	return Look(color * (1.0 - split * 0.7), layers * 0.06 + grit * 0.012 - split * 0.03, 0.0, 0.0, 1.0);
}

Look get_shroud(vec2 p) {
	float folds = 0.5 + 0.5 * sin(p.x * 15.0 + sin(p.y * 6.0));
	float grime = wrapped_cloud(p * vec2(1.0, 2.0), 9.0, 61.0);
	Look cloth = Look(vec3(0.085, 0.070, 0.095) * mix(0.4, 1.3, folds) * mix(0.5, 1.3, grime), folds * 0.05, 0.0, 0.0, 1.0);
	float holes = wrapped_cloud(p * vec2(1.0, 2.0), 7.0, 81.0);
	cloth.cover = step(p.y, 0.92 - 0.3 * wrapped_cloud(vec2(p.x, 0.3), 9.0, 71.0)) * step(holes, 0.62);
	return cloth;
}

Look get_circle(vec2 p) {
	vec2 q = p * 2.0 - 1.0;
	float away = length(q);
	float around = atan(q.y, q.x) / 6.2831853;
	float worn = wrapped_cloud(p, 9.0, 151.0);
	float line = min(abs(away - 0.90) - 0.020, abs(away - 0.68) - 0.012);
	for (int side = 0; side < 7; side++) {
		float from = 6.2831853 * float(side) / 7.0;
		float to = 6.2831853 * float(side + 3) / 7.0;
		line = min(line, stroke(q, vec2(cos(from), sin(from)) * 0.68, vec2(cos(to), sin(to)) * 0.68, 0.010, 0.010));
	}
	float cell = around * 21.0;
	vec2 rune = vec2(fract(cell) - 0.5, (away - 0.79) * 8.0);
	float pick = hash21(vec2(floor(cell), 3.0));
	line = min(line, min(abs(rune.x) - 0.05 + step(0.42, abs(rune.y)), abs(rune.y - rune.x * mix(-1.6, 1.6, pick)) - 0.07 + step(0.26, abs(rune.x))) * 0.1);
	Look look = Look(mix(vec3(0.13, 0.11, 0.105), vec3(0.07, 0.06, 0.065), worn), 0.0, 0.0, 0.0, 0.0);
	look.cover = step(line, 0.0) * step(worn, 0.60);
	look.height = 0.01;
	return look;
}

Look get_look(vec2 uv) {
	if (uv.y < WALL_SHARE) {
		return get_slate(vec2(uv.x, uv.y / WALL_SHARE));
	}
	vec2 p = vec2(fract(uv.x) * 4.0, clamp((uv.y - WALL_SHARE) * 4.0, 0.0, 1.0));
	if (p.x < 0.5) {
		return get_shroud(vec2(p.x * 2.0, p.y));
	}
	if (p.x < 0.75) {
		return get_iron(p * vec2(4.0, 2.0));
	}
	if (p.x < 1.0) {
		return get_wax(p * vec2(4.0, 2.0));
	}
	if (p.x < 2.0) {
		return get_crack(p - vec2(1.0, 0.0), SOUL);
	}
	if (p.x < 3.0) {
		return get_bones(p - vec2(2.0, 0.0));
	}
	return get_circle(p - vec2(3.0, 0.0));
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
