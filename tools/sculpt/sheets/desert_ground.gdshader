shader_type canvas_item;
render_mode blend_disabled, unshaded;

#include "wrapped_noise.gdshaderinc"
#include "wrapped_cells.gdshaderinc"

uniform int layer;

const float METERS = 7.0;
const float ROWS = 6.0;
const float COLUMNS = 5.0;
const vec3 SAND_DARK = vec3(0.050, 0.041, 0.033);
const vec3 SAND_PALE = vec3(0.112, 0.092, 0.071);
const vec3 GRAVEL = vec3(0.088, 0.075, 0.062);
const vec3 STONE_DARK = vec3(0.040, 0.037, 0.036);
const vec3 STONE_PALE = vec3(0.118, 0.107, 0.095);
const vec3 STONE_RED = vec3(0.092, 0.056, 0.042);

struct Soil {
	vec3 color;
	float height;
};

void lay_pebbles(inout Soil soil, vec2 uv, float cells, float seed, float share) {
	vec2 id;
	vec2 away = get_edges(uv, cells, seed, id);
	float size = mix(0.10, 0.30, hash21(id + 2.0));
	float field = smoothstep(0.46, 0.66, wrapped_cloud(uv, 5.0, seed + 3.0));
	if (hash21(id) < share * field && away.x < size) {
		float dome = sqrt(1.0 - away.x / size);
		soil.color = mix(GRAVEL * 0.55, GRAVEL * 1.5, hash21(id + 4.0)) * mix(0.45, 1.1, dome);
		soil.height += 0.008 + dome * 0.75 / cells;
	}
}

Soil get_sand(vec2 uv) {
	float wide = wrapped_cloud(uv, 3.0, 3.0);
	float grit = wrapped_cloud(uv, 110.0, 7.0);
	float soft = wrapped_cloud(uv, 14.0, 9.0);
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 4.0, 21.0), wrapped_cloud(uv, 4.0, 27.0)) - 0.5) * 0.16;
	float line = sin((bent.y * 26.0 + bent.x * 7.0) * 6.2832 + soft * 5.0);
	float blown = smoothstep(0.42, 0.62, wrapped_cloud(uv, 4.0, 33.0));
	float ripple = (0.5 + 0.5 * line) * blown;
	Soil soil;
	soil.height = 0.03 + wide * 0.02 + soft * 0.016 + ripple * 0.013 + grit * 0.005;
	soil.color = mix(SAND_DARK, SAND_PALE, clamp(wide * 0.62 + soft * 0.42 + ripple * 0.16 - 0.10, 0.0, 1.0)) * mix(0.72, 1.22, grit);
	lay_pebbles(soil, uv, 46.0, 40.0, 0.55);
	lay_pebbles(soil, uv, 83.0, 60.0, 0.65);
	return soil;
}

float get_carving(vec2 inside, vec2 size, float kind) {
	vec2 p = (inside - 0.5) * size;
	vec2 q = abs(p);
	vec2 half_size = size * 0.5 - 0.17;
	float frame = abs(max(q.x - half_size.x, q.y - half_size.y)) - 0.016;
	float sun = abs(length(p) - 0.26) - 0.020;
	float disc = length(p) - 0.10;
	float rays = max(abs(fract(atan(p.y, p.x) * 12.0 / 6.2832) - 0.5) * length(p) * 0.52 - 0.012, abs(length(p) - 0.38) - 0.07);
	return kind < 0.5 ? min(frame, min(sun, min(disc, rays))) : frame;
}

Soil get_paving(vec2 uv) {
	float grit = wrapped_cloud(uv, 120.0, 3.0);
	float worn = wrapped_cloud(uv, 12.0, 5.0);
	vec2 bent = uv + (vec2(wrapped_cloud(uv, 9.0, 31.0), wrapped_cloud(uv, 9.0, 37.0)) - 0.5) * 0.020;
	float row = floor(bent.y * ROWS);
	float shifted = bent.x * COLUMNS + hash21(vec2(mod(row, ROWS), 4.0)) * 0.9 + mod(row, 2.0) * 0.5;
	vec2 inside = vec2(fract(shifted), fract(bent.y * ROWS));
	vec2 id = vec2(mod(floor(shifted), COLUMNS), mod(row, ROWS)) + 13.0;
	vec2 size = METERS / vec2(COLUMNS, ROWS);
	float cut = mix(0.38, 0.62, hash21(id + 2.0));
	bool is_split = hash21(id) < 0.40;
	if (is_split) {
		float part = step(cut, inside.x);
		inside.x = part > 0.5 ? (inside.x - cut) / (1.0 - cut) : inside.x / cut;
		size.x *= part > 0.5 ? 1.0 - cut : cut;
		id += part * 31.0;
	}
	vec2 rim = min(inside, 1.0 - inside) * size;
	float corner = rim.x + rim.y - mix(0.03, 0.42, pow(hash21(id + 5.0), 2.0));
	float edge = min(min(rim.x, rim.y), corner * 0.7) - 0.004 - 0.045 * wrapped_cloud(uv, 30.0, 9.0);
	vec2 piece;
	vec2 shards = get_edges(uv, 13.0, 60.0, piece);
	float crack = smoothstep(0.040, 0.0, shards.y - shards.x) * step(0.45, hash21(id + 6.0)) * smoothstep(0.35, 0.6, worn + 0.10);
	float body = smoothstep(0.0, 0.040, edge);
	vec2 tilt = (hash22(id + 7.0) - 0.5) * 0.040;
	float carved = is_split ? 0.0 : smoothstep(0.012, -0.010, get_carving(inside, size, step(0.45, hash21(id + 9.0)))) * smoothstep(0.35, 0.55, worn + 0.1);
	float height = body * (0.050 + hash21(id + 1.0) * 0.020 + dot(inside - 0.5, tilt)) + grit * 0.006 + worn * 0.012 - crack * 0.026 - carved * 0.016;
	vec3 stone = mix(STONE_DARK, STONE_PALE, clamp(hash21(id + 3.0) * 0.45 + worn * 0.7 - 0.05, 0.0, 1.0));
	stone = mix(stone, STONE_RED * (0.6 + worn * 0.8), step(0.80, hash21(id + 4.0)) * 0.6);
	stone *= mix(0.70, 1.20, grit) * mix(0.72, 1.0, smoothstep(0.0, 0.16, edge));
	stone += vec3(0.030, 0.026, 0.021) * smoothstep(0.06, 0.025, edge) * body * worn;
	stone *= 1.0 - max(crack * 0.75, carved * 0.55);
	Soil sand = get_sand(uv);
	float drift = smoothstep(0.050, 0.074, 0.030 + wrapped_cloud(uv, 5.0, 71.0) * 0.105 - height * 0.42);
	float filled = max(1.0 - body, drift);
	return Soil(mix(stone, sand.color * mix(0.62, 1.0, drift), filled), mix(height, sand.height * 0.8 + drift * 0.030, filled));
}

Soil get_soil(vec2 uv, bool is_paving) {
	if (is_paving) {
		return get_paving(uv);
	}
	return get_sand(uv);
}

vec2 get_slope(vec2 uv, bool is_paving) {
	const float STEP = 1.0 / 1024.0;
	float here = get_soil(uv, is_paving).height;
	float right = get_soil(uv + vec2(STEP, 0.0), is_paving).height;
	float down = get_soil(uv + vec2(0.0, STEP), is_paving).height;
	return normalize(vec3(here - right, here - down, STEP * METERS * 1.1)).xy * 0.5 + 0.5;
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}

void fragment() {
	if (layer == 2) {
		COLOR = vec4(get_slope(UV, false), get_slope(UV, true));
	} else {
		Soil soil = get_soil(UV, layer == 1);
		float height = clamp(soil.height * 9.0, 0.0, 1.0);
		COLOR = vec4(to_srgb(soil.color), layer == 0 ? 0.76 + height * 0.24 : height);
	}
}
