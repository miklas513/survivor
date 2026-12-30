shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "sheet_cells.gdshaderinc"

uniform int layer;

const vec2 METERS = vec2(3.2, 2.4);
const float WALL_SHARE = 0.75;
const float COURSES = 2.0;
const float BLOCKS = 2.0;
const vec3 STONE_DARK = vec3(0.090, 0.083, 0.074);
const vec3 STONE_PALE = vec3(0.285, 0.262, 0.222);
const vec3 JOINT = vec3(0.052, 0.046, 0.040);
const vec3 LAPIS = vec3(0.020, 0.050, 0.130);
const vec3 OCHRE = vec3(0.150, 0.040, 0.020);
const vec3 GOLD = vec3(0.330, 0.190, 0.050);
const vec3 STRAW_DARK = vec3(0.050, 0.036, 0.018);
const vec3 STRAW_PALE = vec3(0.230, 0.172, 0.086);
const vec3 DRIED_BLOOD = vec3(0.050, 0.010, 0.008);

float get_box(vec2 p, vec2 half_size) {
	vec2 q = abs(p) - half_size;
	return max(q.x, q.y);
}

float get_bird(vec2 p) {
	float body = length((turned(0.5) * p) * vec2(1.0, 2.1)) - 0.24;
	float head = length(p - vec2(-0.15, -0.23)) - 0.085;
	float beak = stroke(p, vec2(-0.20, -0.22), vec2(-0.33, -0.17), 0.030, 0.008);
	float legs = min(stroke(p, vec2(-0.02, 0.05), vec2(-0.04, 0.34), 0.022, 0.018), stroke(p, vec2(-0.12, 0.35), vec2(0.06, 0.35), 0.018, 0.018));
	return min(min(body, head), min(beak, legs));
}

float get_eye(vec2 p) {
	float lid = max(length(p - vec2(0.0, 0.20)) - 0.36, length(p + vec2(0.0, 0.16)) - 0.32);
	float rim = abs(lid) - 0.020;
	float drop = min(stroke(p, vec2(-0.02, 0.15), vec2(-0.06, 0.36), 0.026, 0.012), stroke(p, vec2(0.05, 0.15), vec2(0.26, 0.32), 0.022, 0.010));
	float brow = stroke(p, vec2(-0.30, -0.16), vec2(0.30, -0.22), 0.022, 0.018);
	return min(min(rim, length(p + vec2(0.0, -0.02)) - 0.075), min(drop, brow));
}

float get_ankh(vec2 p) {
	float loop = abs(length((p + vec2(0.0, 0.17)) * vec2(1.35, 1.0)) - 0.13) - 0.028;
	return min(loop, min(get_box(p - vec2(0.0, 0.17), vec2(0.032, 0.20)), get_box(p - vec2(0.0, 0.02), vec2(0.19, 0.030))));
}

float get_waves(vec2 p) {
	float wave = abs(fract(p.x * 4.0) - 0.5) * 0.18 - 0.045;
	float rows = min(abs(p.y + 0.18 + wave), min(abs(p.y + wave), abs(p.y - 0.18 + wave))) - 0.024;
	return max(rows, abs(p.x) - 0.34);
}

float get_man(vec2 p) {
	float head = length(p - vec2(0.0, -0.27)) - 0.075;
	float body = min(stroke(p, vec2(0.0, -0.17), vec2(0.02, 0.08), 0.060, 0.080), stroke(p, vec2(0.02, 0.08), vec2(-0.20, 0.14), 0.055, 0.045));
	float shin = min(stroke(p, vec2(-0.20, 0.14), vec2(-0.16, 0.36), 0.040, 0.030), stroke(p, vec2(0.02, 0.10), vec2(0.16, 0.36), 0.050, 0.030));
	float arm = stroke(p, vec2(0.0, -0.12), vec2(-0.27, -0.10), 0.030, 0.022);
	return min(min(head, body), min(shin, arm));
}

float get_glyph(vec2 p, float kind) {
	if (kind < 0.2) {
		return get_bird(p);
	}
	if (kind < 0.4) {
		return get_eye(p);
	}
	if (kind < 0.6) {
		return get_ankh(p);
	}
	return kind < 0.8 ? get_waves(p) : get_man(p);
}

Look get_masonry(vec2 uv) {
	float grit = wrapped_cloud(uv, 52.0, 3.0);
	float worn = wrapped_cloud(uv, 6.0, 5.0);
	float layers = wrapped_cloud(uv, 5.0, 11.0);
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 12.0, 31.0), wrapped_cloud(uv, 12.0, 37.0)) - 0.5) * 0.012;
	float course = bent.y * COURSES + 0.5;
	float row = floor(course);
	float shifted = bent.x * BLOCKS + mod(row, 2.0) * 0.5;
	vec2 inside = vec2(fract(shifted), fract(course));
	vec2 id = vec2(mod(floor(shifted), BLOCKS), mod(row, COURSES)) + 21.0;
	vec2 rim = min(inside, 1.0 - inside) * METERS / vec2(BLOCKS, COURSES);
	float corner = (rim.x + rim.y - mix(0.01, 0.16, pow(hash21(id + 5.0), 3.0))) * 0.7;
	float edge = min(min(rim.x, rim.y), corner) - 0.001 - 0.012 * wrapped_cloud(uv, 30.0, 11.0);
	float body = smoothstep(0.0, 0.015, edge);
	float chips = smoothstep(0.58, 0.66, wrapped_cloud(uv, 18.0, 15.0));
	float height = body * (0.040 + hash21(id + 1.0) * 0.016) + grit * 0.009 + layers * 0.016 - chips * 0.012;
	vec3 stone = mix(STONE_DARK, STONE_PALE, clamp(hash21(id + 3.0) * 0.35 + worn * 0.5 + layers * 0.45 - 0.18, 0.0, 1.0));
	stone *= mix(0.68, 1.22, grit) * mix(0.72, 1.0, smoothstep(0.0, 0.08, edge));
	stone += vec3(0.045, 0.036, 0.026) * smoothstep(0.045, 0.02, edge) * body * worn * 1.3;
	float stain = smoothstep(0.50, 0.68, wrapped_cloud(uv, 9.0, 51.0));
	stone *= 1.0 - stain * 0.30;
	return Look(mix(JOINT * mix(0.5, 1.6, grit), stone, body), height, 0.0, 0.0, 1.0);
}

Look get_inscription(vec2 p) {
	Look look = get_masonry(vec2(p.x * 0.25 + 0.03, p.y * 0.21 + 0.27));
	float worn = wrapped_cloud(p * vec2(1.0, 2.0), 5.0, 61.0);
	float rim = min(p.x, 1.0 - p.x);
	vec2 cells = vec2(1.0, 4.0);
	vec2 tile = (p - vec2(0.12, 0.0)) / vec2(0.76, 1.0) * cells;
	vec2 id = floor(tile);
	float glyph = get_glyph((fract(tile) - 0.5) * 1.12, hash21(id + 3.0));
	float inner = step(0.12, rim);
	float carved = smoothstep(0.018, -0.012, glyph) * inner;
	float frame = smoothstep(0.012, -0.004, abs(rim - 0.075) - 0.014);
	float kept = smoothstep(0.36, 0.56, worn);
	vec3 pigment = mix(LAPIS, OCHRE, step(0.62, hash21(id + 8.0)));
	look.color *= 1.0 - max(carved, frame) * 0.62;
	look.color = mix(look.color, mix(pigment, LAPIS, frame), max(carved, frame) * kept * 0.80);
	look.height -= max(carved, frame) * 0.022;
	return look;
}

Look get_steel(vec2 p) {
	float rust = wrapped_cloud(p, 10.0, 131.0);
	float foot = smoothstep(0.35, 0.75, p.y + (rust - 0.5) * 0.5);
	vec3 steel = vec3(0.560, 0.545, 0.520) * mix(0.70, 1.10, wrapped_cloud(p, 40.0, 137.0));
	return Look(mix(steel, vec3(0.120, 0.050, 0.026) * mix(0.6, 1.4, rust), foot), rust * 0.02, 0.0, 0.25 * (1.0 - foot), 1.0);
}

Look get_gold(vec2 p) {
	float worn = wrapped_cloud(p, 9.0, 151.0);
	float grit = wrapped_cloud(p, 40.0, 157.0);
	float bare = smoothstep(0.50, 0.60, worn);
	return Look(mix(GOLD * mix(0.5, 1.2, grit), vec3(0.050, 0.030, 0.018), bare), worn * 0.03 - bare * 0.01, 0.0, 1.0 - bare, 1.0);
}

Look get_straw(vec2 p) {
	p.y = 1.0 - p.y;
	Look look = Look(STRAW_DARK, 0.0, 0.0, 0.0, 0.0);
	for (int blade = 0; blade < 13; blade++) {
		vec2 id = vec2(float(blade), 41.0);
		float spread = hash21(id) - 0.5;
		vec2 root = vec2(0.5 + spread * 0.20, 0.0);
		vec2 middle = root + vec2(spread * 0.34, mix(0.25, 0.52, hash21(id + 3.0)));
		vec2 tip = middle + vec2(spread * 0.62, mix(0.10, 0.40, hash21(id + 5.0)) - abs(spread) * 0.45);
		float away = min(stroke(p, root, middle, 0.020, 0.016), stroke(p, middle, tip, 0.016, 0.004));
		if (away < 0.0) {
			look.color = mix(STRAW_DARK, STRAW_PALE, clamp(p.y * 1.3, 0.0, 1.0)) * mix(0.55, 1.2, hash21(id + 7.0));
			look.cover = 1.0;
			look.height = 0.01 * hash21(id + 9.0);
		}
	}
	return look;
}

Look get_trap(vec2 p) {
	float rust = wrapped_cloud(p, 9.0, 171.0);
	float grit = wrapped_cloud(p, 44.0, 177.0);
	vec2 tile = fract(p * 4.0) - 0.5;
	vec2 id = floor(p * 4.0);
	float hole = length(tile) - 0.235;
	float collar = abs(length(tile) - 0.285) - 0.032;
	float seam = abs(max(abs(tile.x), abs(tile.y)) - 0.485) - 0.012;
	float rivet = length(abs(tile) - 0.405) - 0.032;
	vec3 iron = mix(vec3(0.034, 0.036, 0.042), vec3(0.060, 0.044, 0.036), smoothstep(0.42, 0.62, rust)) * mix(0.6, 1.3, grit);
	float gore = smoothstep(0.50, 0.66, wrapped_cloud(p, 6.0, 183.0) + 0.10 * hash21(id));
	iron = mix(iron, DRIED_BLOOD * mix(0.7, 1.5, grit), gore * 0.35);
	iron = mix(iron, vec3(0.125, 0.105, 0.090) * mix(0.6, 1.2, grit), max(smoothstep(0.012, -0.010, collar), smoothstep(0.010, -0.010, rivet)) * 0.85);
	iron *= 1.0 - smoothstep(0.010, -0.006, seam) * 0.7;
	float open = smoothstep(0.012, -0.012, hole);
	float height = 0.030 + rust * 0.012 + smoothstep(0.012, -0.010, collar) * 0.025 + smoothstep(0.010, -0.010, rivet) * 0.020;
	return Look(mix(iron, vec3(0.0025, 0.002, 0.002), open), mix(height, 0.0, open), 0.0, 0.35 * (1.0 - open), 1.0);
}

Look get_look(vec2 uv) {
	if (uv.y < WALL_SHARE) {
		return get_masonry(vec2(uv.x, uv.y / WALL_SHARE));
	}
	vec2 p = vec2(fract(uv.x) * 4.0, clamp((uv.y - WALL_SHARE) * 4.0, 0.0, 1.0));
	if (p.x < 0.5) {
		return get_inscription(vec2(p.x * 2.0, p.y));
	}
	if (p.x < 0.75) {
		return get_steel(p * vec2(4.0, 2.0));
	}
	if (p.x < 1.0) {
		return get_gold(p * vec2(4.0, 2.0));
	}
	if (p.x < 2.0) {
		return get_straw(p - vec2(1.0, 0.0));
	}
	if (p.x < 3.0) {
		return get_bones(p - vec2(2.0, 0.0));
	}
	return get_trap(p - vec2(3.0, 0.0));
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
