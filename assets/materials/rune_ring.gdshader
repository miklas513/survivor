shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

#include "lifted.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec2 band = vec2(0.76, 0.94);
uniform float glyphs = 24.0;
uniform float turn_speed = 0.10;
uniform float backing = 0.62;
uniform float barbs = 0.0;
instance uniform vec4 ring_color : source_color = vec4(1.0);

varying vec2 inside;

float get_line(float distance_to_line, float width) {
	return smoothstep(width, width * 0.35, abs(distance_to_line));
}

float get_glyph(vec2 cell, float pick) {
	float stem = get_line(cell.x + 0.14, 0.10) * step(abs(cell.y), 0.38);
	float slant = get_line(cell.y - cell.x * mix(-1.7, 1.7, step(0.5, pick)) - 0.10, 0.13) * step(abs(cell.x), 0.22);
	float foot = get_line(cell.y + 0.30, 0.09) * step(abs(cell.x), 0.24) * step(0.6, fract(pick * 7.0));
	return max(stem, max(slant, foot));
}

void vertex() {
	inside = UV * 2.0 - 1.0;
	POSITION = get_lifted_position(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX);
}

void fragment() {
	float away = length(inside);
	float around = atan(inside.y, inside.x) / TAU + 0.5;
	float smoke = texture(noise, inside * 0.9 + vec2(TIME * 0.02, -TIME * 0.03)).r;
	float worn = smoothstep(0.30, 0.52, texture(noise, inside * 2.1 + 0.3).r);
	float middle = (band.x + band.y) * 0.5;
	float width = band.y - band.x;
	float lines = max(get_line(away - band.y, 0.016), get_line(away - band.x, 0.012) * 0.8);
	float cell = around * glyphs + TIME * turn_speed;
	float number = mod(floor(cell), glyphs);
	float pick = fract(sin(number * 12.9898 + 1.7) * 437.585);
	float glyph = get_glyph(vec2(fract(cell) - 0.5, (away - middle) / width * 1.25), pick) * step(band.x, away) * step(away, band.y);
	float spike = 0.0;
	if (barbs > 0.0) {
		float side = (fract(around * barbs) - 0.5) / barbs * TAU * away;
		spike = smoothstep(0.012, 0.0, abs(side) - (away - band.x + 0.26) * 0.34) * step(band.x - 0.26, away) * step(away, band.x + 0.02);
	}
	float drawn = max(max(lines, glyph) * mix(0.45, 1.0, worn), spike);
	float pulse = 0.86 + 0.14 * sin(TIME * 2.2);
	float ground = smoothstep(band.x - 0.16, band.x + 0.03, away + (smoke - 0.5) * 0.14) * smoothstep(1.0, band.y + 0.01, away + (smoke - 0.5) * 0.06);
	float haze = ground * smoothstep(0.42, 0.72, smoke) * 0.35;
	ALBEDO = mix(ring_color.rgb * mix(0.05, 0.55, haze), (ring_color.rgb * 1.12 + 0.04), drawn) * mix(1.0, pulse, drawn);
	ALPHA = clamp(max(drawn * 0.96, ground * backing), 0.0, 1.0) * ring_color.a * smoothstep(1.0, 0.97, away);
}
