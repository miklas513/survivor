shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled;

#include "sculpt_field.gdshaderinc"
#include "sculpt_paint.gdshaderinc"

uniform int layer;
uniform bool has_headwear = false;
uniform float shade_strength = 0.72;
uniform float occlusion_reach = 0.16;
uniform float saturation = 0.70;
uniform vec3 mud : source_color = vec3(0.20, 0.16, 0.12);
uniform float mud_height = 0.42;

const float GOLDEN = 2.399963;

varying vec3 low_point;
varying vec3 low_normal;
varying float group;

vec3 get_slope(vec3 p, float reach, Region region) {
	const vec2 SIDE = vec2(1.0, -1.0);
	return normalize(SIDE.xyy * map(p + SIDE.xyy * reach, region).x + SIDE.yyx * map(p + SIDE.yyx * reach, region).x
		+ SIDE.yxy * map(p + SIDE.yxy * reach, region).x + SIDE.xxx * map(p + SIDE.xxx * reach, region).x);
}

vec3 get_fine_normal(vec3 p, Piece piece, float reach, Region region) {
	const vec2 SIDE = vec2(1.0, -1.0);
	return normalize(
		SIDE.xyy * (map(p + SIDE.xyy * reach, region).x - relief(p + SIDE.xyy * reach, piece))
		+ SIDE.yyx * (map(p + SIDE.yyx * reach, region).x - relief(p + SIDE.yyx * reach, piece))
		+ SIDE.yxy * (map(p + SIDE.yxy * reach, region).x - relief(p + SIDE.yxy * reach, piece))
		+ SIDE.xxx * (map(p + SIDE.xxx * reach, region).x - relief(p + SIDE.xxx * reach, piece)));
}

float get_openness(vec3 p, vec3 n, Region region) {
	float open = 0.0;
	for (int i = 0; i < 12; i++) {
		float up = 1.0 - (float(i) + 0.5) / 12.0;
		float flat_part = sqrt(1.0 - up * up);
		vec3 way = normalize(vec3(cos(float(i) * GOLDEN) * flat_part, sin(float(i) * GOLDEN) * flat_part, up));
		way = normalize(way + n * 0.9 * step(0.0, dot(way, n)));
		way *= sign(dot(way, n) + 0.0001);
		float lit = 1.0;
		for (int j = 1; j <= 4; j++) {
			float t = occlusion_reach * float(j * j) / 16.0;
			lit = min(lit, clamp(0.25 + map(p + n * 0.004 + way * t, region).x / t * 1.4, 0.0, 1.0));
		}
		open += lit;
	}
	return smoothstep(0.05, 0.95, open / 12.0);
}

float get_edge(vec3 p, vec3 n, Region region) {
	const float DEPTH = 0.012;
	return clamp((map(p - n * DEPTH, region).x + DEPTH) / DEPTH * 1.6 - 0.25, 0.0, 1.0);
}

vec3 to_linear(vec3 color) {
	return mix(pow((color + 0.055) / 1.055, vec3(2.4)), color / 12.92, lessThan(color, vec3(0.04045)));
}

float get_glow(Piece piece, Look look) {
	if (piece.surface == GLOW) {
		return 1.0;
	}
	if (piece.surface == FLAME || piece.surface == MINERAL) {
		return clamp(look.glow.r, 0.0, 1.0);
	}
	return piece.surface == CRYSTAL ? 0.5 : 0.0;
}

void vertex() {
	low_point = VERTEX;
	low_normal = NORMAL;
	group = has_headwear ? step(CUSTOM0.w, -0.5) : -1.0;
	POSITION = vec4(CUSTOM0.x * 2.0 - 1.0, CUSTOM0.y * 2.0 - 1.0, 0.5, 1.0);
}

void fragment() {
	vec3 p = low_point;
	vec3 n = normalize(low_normal);
	Region region = get_region(p, layer == 0 ? occlusion_reach : 0.05, round(group));
	for (int i = 0; i < 6; i++) {
		float d = map(p, region).x;
		p -= get_slope(p, 0.003, region) * clamp(d, -0.03, 0.03) * 0.9;
	}
	float found = map(p, region).y;
	Piece piece = get_piece(found);
	vec3 fine = get_fine_normal(p, piece, 0.0028, region);
	if (dot(fine, n) < -0.2) {
		fine = n;
	}
	if (layer == 1) {
		ALBEDO = to_linear(fine * 0.5 + 0.5);
	} else {
		float edge = get_edge(p, fine, region);
		Look look = paint(p, fine, piece, edge);
		if (layer == 0) {
			vec3 soft = get_slope(p, 0.012, region);
			float open = get_openness(p, soft, region);
			float splash = smoothstep(mud_height, 0.0, p.y + cloud(p * 14.0) * 0.24 - 0.08);
			vec3 worn = mix(look.color, mud, splash * 0.75);
			float sky = mix(0.62, 1.08, smoothstep(-0.8, 0.9, fine.y));
			vec3 color = worn * mix(1.0, open * sky, shade_strength);
			color = mix(vec3(dot(color, vec3(0.3, 0.55, 0.15))), color, saturation);
			ALBEDO = piece.surface == GLOW || piece.surface == FLAME || piece.surface == CRYSTAL ? look.color : color;
		} else {
			ALBEDO = to_linear(vec3(look.metal * (1.0 - look.rough * 0.35), get_glow(piece, look), 1.0));
		}
	}
}
