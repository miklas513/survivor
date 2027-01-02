#include "brush_mask.gdshaderinc"

uniform sampler2D marks : filter_linear_mipmap, repeat_disable;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform int mark = 0;
uniform float turn_speed = 0.0;

const float MARKS_PER_SIDE = 3.0;
const float MARK_EDGE = 0.96875;
const float REDRAWS = 5.0;

vec4 get_mark(vec2 inside) {
	float redraw = floor(TIME * REDRAWS);
	vec2 shake = vec2(texture(noise, inside * 0.35 + redraw * 0.37).r, texture(noise, inside * 0.35 - redraw * 0.23).r) - 0.5;
	float angle = TIME * turn_speed;
	vec2 spot = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * inside + shake * 0.025;
	vec2 cell = vec2(float(mark % 3), float(mark / 3));
	vec2 uv = (cell + clamp(spot * MARK_EDGE, -0.995, 0.995) * 0.5 + 0.5) / MARKS_PER_SIDE;
	return texture(marks, uv);
}
