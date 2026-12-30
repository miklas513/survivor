shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "sheet_cells.gdshaderinc"

uniform int layer;

const vec2 METERS = vec2(3.2, 2.4);
const float WALL_SHARE = 0.75;
const float SPOKES = 8.0;
const vec3 STONE_DARK = vec3(0.050, 0.048, 0.052);
const vec3 STONE_PALE = vec3(0.150, 0.142, 0.140);
const vec3 WOOD_DARK = vec3(0.012, 0.010, 0.010);
const vec3 WOOD_PALE = vec3(0.095, 0.070, 0.054);
const vec3 EMBER = vec3(1.0, 0.24, 0.025);

Look get_stone(vec2 uv) {
	float grit = wrapped_cloud(uv, 60.0, 5.0);
	float worn = wrapped_cloud(uv, 6.0, 7.0);
	float chips = wrapped_cloud(uv, 19.0, 15.0);
	float pits = smoothstep(0.66, 0.74, wrapped_cloud(uv, 44.0, 25.0));
	float split = smoothstep(0.018, 0.0, abs(wrapped_cloud(uv, 5.0, 9.0) - 0.5)) * smoothstep(0.45, 0.6, worn);
	vec3 color = mix(STONE_DARK, STONE_PALE, clamp(worn * 0.7 + chips * 0.6 - 0.18, 0.0, 1.0)) * mix(0.62, 1.25, grit);
	color *= (1.0 - split * 0.65) * (1.0 - pits * 0.5);
	return Look(color, chips * 0.05 + grit * 0.012 - split * 0.03 - pits * 0.02, 0.0, 0.0, 1.0);
}

Look get_banner(vec2 p) {
	float folds = 0.5 + 0.5 * sin(p.x * 15.0 + sin(p.y * 6.0));
	float grime = wrapped_cloud(p * vec2(1.0, 2.0), 9.0, 61.0);
	Look cloth = Look(vec3(0.070, 0.012, 0.011) * mix(0.4, 1.3, folds) * mix(0.4, 1.3, grime), folds * 0.05, 0.0, 0.0, 1.0);
	float mark = min(stroke(p, vec2(0.5, 0.18), vec2(0.5, 0.58), 0.05, 0.03), stroke(p, vec2(0.26, 0.30), vec2(0.74, 0.30), 0.04, 0.04));
	cloth.color = mix(cloth.color, vec3(0.20, 0.15, 0.09) * mix(0.4, 1.1, folds), step(mark, 0.0) * step(grime, 0.62));
	float burnt = 0.86 - 0.42 * wrapped_cloud(vec2(p.x, 0.3), 9.0, 71.0);
	float holes = wrapped_cloud(p * vec2(1.0, 2.0), 7.0, 81.0);
	cloth.color *= smoothstep(-0.02, 0.22, burnt - p.y) * smoothstep(0.62, 0.52, holes);
	cloth.cover = step(p.y, burnt) * step(holes, 0.61);
	return cloth;
}

Look get_burnt_wood(vec2 p) {
	float grain = wrapped_cloud(vec2(p.x * 3.0, p.y * 0.5), 14.0, 141.0);
	float scales = wrapped_cloud(p * vec2(1.0, 2.0), 16.0, 147.0);
	float split = smoothstep(0.06, 0.0, abs(scales - 0.5));
	vec3 color = mix(WOOD_DARK, WOOD_PALE, clamp(grain * 1.1 - 0.25, 0.0, 1.0)) * (1.0 - split * 0.7);
	return Look(color, grain * 0.05 - split * 0.03, 0.0, 0.0, 1.0);
}

Look get_wheel(vec2 p) {
	vec2 q = p * 2.0 - 1.0;
	float away = length(q);
	float around = atan(q.y, q.x) / 6.2831853;
	float lost = step(0.16, abs(around - 0.10));
	float ring = abs(away - 0.82) - 0.095;
	float hoop = abs(away - 0.93) - 0.030;
	float hub = away - 0.17;
	float cell = floor(around * SPOKES + 0.5);
	float angle = cell / SPOKES * 6.2831853;
	float whole = step(0.26, hash21(vec2(mod(cell, SPOKES), 5.0)));
	float spoke = stroke(q, vec2(0.0), vec2(cos(angle), sin(angle)) * mix(0.42, 0.80, whole), 0.055, 0.045);
	Look wood = get_burnt_wood(p * 1.7);
	wood.color *= 1.5;
	wood.height += 0.05;
	wood.cover = max(step(min(hub, spoke), 0.0), step(ring, 0.0) * lost);
	if (hoop < 0.0 && lost > 0.0 || away < 0.085) {
		Look iron = get_iron(p);
		iron.height += 0.07;
		return iron;
	}
	return wood;
}

Look get_look(vec2 uv) {
	if (uv.y < WALL_SHARE) {
		return get_stone(vec2(uv.x, uv.y / WALL_SHARE));
	}
	vec2 p = vec2(fract(uv.x) * 4.0, clamp((uv.y - WALL_SHARE) * 4.0, 0.0, 1.0));
	if (p.x < 0.5) {
		return get_banner(vec2(p.x * 2.0, p.y));
	}
	if (p.x < 0.75) {
		return get_iron(p * vec2(4.0, 2.0));
	}
	if (p.x < 1.0) {
		return get_burnt_wood(p * vec2(4.0, 2.0));
	}
	if (p.x < 2.0) {
		return get_crack(p - vec2(1.0, 0.0), EMBER);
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
