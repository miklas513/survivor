shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

#include "brush_mask.gdshaderinc"

uniform vec4 color : source_color = vec4(0.45, 0.95, 0.25, 0.6);
uniform sampler2D picture : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float crest_strength = 1.0;
uniform float age : hint_range(0.0, 1.0) = 0.0;

const float REPEATS = 3.0;
const float CREST_DEPTH = 0.36;
const float REDRAWS = 7.0;

varying vec2 spot;

void vertex() {
	spot = VERTEX.xz;
}

void fragment() {
	float away = length(spot);
	float around = atan(spot.y, spot.x) / TAU;
	float redraw = floor(TIME * REDRAWS);
	float patches = texture(noise, spot * 0.45 + redraw * 0.013).r;
	float left = step(age * 0.75 + 0.1, patches);
	float depth = (1.0 - away) / CREST_DEPTH;
	float detail = log2(max(length(dFdx(spot)), length(dFdy(spot))) * 1024.0 * REPEATS / TAU);
	vec4 look = textureLod(picture, vec2(around * REPEATS + redraw * 0.006, clamp(depth, 0.004, 0.996)), max(detail, 0.0));
	float crest = look.a * step(depth, 1.0) * step(0.0, depth) * step(0.5, crest_strength);
	float streak = step(0.47, texture(noise, vec2(around * 12.0, away * 0.5 - TIME * 0.06)).r);
	float ground = COLOR.a * step(away + (patches - 0.5) * 0.3, 0.9);
	float wash = ground * mix(0.14, 0.34, streak);
	ALBEDO = mix(color.rgb, get_painted(look.rgb, color.rgb), crest);
	ALPHA = max(crest * 0.92, wash) * left * step(age, 0.985);
}
