shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "sheet_cells.gdshaderinc"

uniform int layer;

const vec2 METERS = vec2(3.2, 2.4);
const float WALL_SHARE = 0.75;
const vec3 STONE_DARK = vec3(0.046, 0.048, 0.042);
const vec3 STONE_PALE = vec3(0.165, 0.162, 0.135);
const vec3 MOSS = vec3(0.046, 0.056, 0.016);
const vec3 REED_DARK = vec3(0.036, 0.034, 0.012);
const vec3 REED_PALE = vec3(0.170, 0.150, 0.064);
const vec3 WOOD_DARK = vec3(0.022, 0.017, 0.012);
const vec3 WOOD_PALE = vec3(0.105, 0.084, 0.056);

Look get_stone(vec2 uv) {
	float layers = wrapped_cloud(uv, 11.0, 3.0);
	float grit = wrapped_cloud(uv, 56.0, 5.0);
	float split = smoothstep(0.030, 0.0, abs(wrapped_cloud(uv, 6.0, 9.0) - 0.5));
	vec3 color = mix(STONE_DARK, STONE_PALE, clamp(layers * 1.2 - 0.2, 0.0, 1.0)) * mix(0.65, 1.25, grit) * (1.0 - split * 0.6);
	float moss = smoothstep(0.52, 0.64, wrapped_cloud(uv, 9.0, 15.0) * 0.8 + grit * 0.2);
	return Look(mix(color, MOSS * mix(0.5, 1.5, grit), moss), layers * 0.05 + grit * 0.012 - split * 0.03 + moss * 0.02, 0.0, 0.0, 1.0);
}

Look get_wood(vec2 p, float seed) {
	float grain_line = wrapped_cloud(vec2(p.x * 2.0, p.y * 0.15), 16.0, seed);
	float moss = smoothstep(0.56, 0.68, wrapped_cloud(p, 9.0, seed + 8.0));
	return Look(mix(mix(WOOD_DARK, WOOD_PALE, smoothstep(0.3, 0.7, grain_line)), MOSS, moss * 0.8), grain_line * 0.05, 0.0, 0.0, 1.0);
}

Look get_reeds(vec2 p) {
	p.y = 1.0 - p.y;
	Look look = Look(REED_DARK, 0.0, 0.0, 0.0, 0.0);
	for (int blade = 0; blade < 14; blade++) {
		vec2 id = vec2(float(blade), 29.0);
		float spread = hash21(id) - 0.5;
		vec2 root = vec2(0.5 + spread * 0.32, 0.0);
		float tall = mix(0.45, 0.98, hash21(id + 3.0)) * (1.0 - abs(spread) * 0.4);
		vec2 middle = root + vec2(spread * 0.10, tall * 0.62);
		bool is_bent = blade % 4 == 1;
		vec2 tip = is_bent ? middle + vec2(sign(spread) * 0.24, -0.16) : root + vec2(spread * 0.62, tall);
		float away = min(stroke(p, root, middle, 0.017, 0.015), stroke(p, middle, tip, 0.015, 0.004));
		bool is_head = blade % 5 == 0 && !is_bent;
		float head = is_head ? stroke(p, mix(middle, tip, 0.45), mix(middle, tip, 0.85), 0.026, 0.024) : 1.0;
		if (min(away, head) < 0.0) {
			look.color = mix(REED_DARK, REED_PALE, clamp(p.y * 1.05, 0.0, 1.0)) * mix(0.50, 1.25, hash21(id + 7.0));
			look.color = head < 0.0 ? vec3(0.058, 0.030, 0.015) * mix(0.6, 1.4, wrapped_cloud(p, 40.0, 7.0)) : look.color;
			look.cover = 1.0;
			look.height = 0.01 * hash21(id + 9.0) + (head < 0.0 ? 0.02 : 0.0);
		}
	}
	return look;
}

Look get_slab(vec2 p) {
	vec2 q = p * 2.0 - 1.0;
	float ragged = (wrapped_cloud(p, 9.0, 33.0) - 0.5) * 0.16;
	float arch = length(vec2(q.x, max(0.0, -q.y - 0.18))) - 0.58;
	float edge = max(max(abs(q.x) - 0.56, q.y - 0.92), arch) + ragged * 0.6;
	float split = abs(q.y - 0.24 - q.x * 0.35 + ragged) - 0.022;
	Look look = get_stone(p);
	look.color *= mix(0.42, 1.10, smoothstep(0.0, -0.10, edge));
	float cross_line = min(max(abs(q.x) - 0.052, abs(q.y + 0.20) - 0.36), max(abs(q.y + 0.30) - 0.050, abs(q.x) - 0.24));
	float runes = max(abs(fract(q.y * 7.0) - 0.5) * 0.14 - 0.018, max(abs(q.x) - 0.34, abs(q.y - 0.58) - 0.20));
	float carved = smoothstep(0.016, -0.008, min(cross_line, runes + (hash21(floor(q * vec2(16.0, 7.0))) > 0.6 ? 0.1 : 0.0)));
	look.color *= 1.0 - carved * 0.72;
	look.height += smoothstep(0.0, -0.08, edge) * 0.05 - carved * 0.025;
	look.cover = step(edge, 0.0) * step(0.0, split);
	return look;
}

Look get_look(vec2 uv) {
	if (uv.y < WALL_SHARE) {
		return get_stone(vec2(uv.x, uv.y / WALL_SHARE));
	}
	vec2 p = vec2(fract(uv.x) * 4.0, clamp((uv.y - WALL_SHARE) * 4.0, 0.0, 1.0));
	if (p.x < 0.5) {
		return get_wood(vec2(p.x * 2.0, p.y), 121.0);
	}
	if (p.x < 0.75) {
		return get_iron(p * vec2(4.0, 2.0));
	}
	if (p.x < 1.0) {
		return get_wood(p * vec2(4.0, 2.0), 141.0);
	}
	if (p.x < 2.0) {
		return get_reeds(p - vec2(1.0, 0.0));
	}
	if (p.x < 3.0) {
		return get_bones(p - vec2(2.0, 0.0));
	}
	return get_slab(p - vec2(3.0, 0.0));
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
