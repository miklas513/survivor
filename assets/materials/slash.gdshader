shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

#include "brush_mask.gdshaderinc"

uniform vec4 color : source_color = vec4(0.88, 0.95, 1.0, 0.9);
uniform sampler2D picture : filter_linear_mipmap, repeat_disable;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float age : hint_range(0.0, 1.0) = 0.0;

const float SWING_SHARE = 0.45;

void fragment() {
	float bristle = texture(noise, vec2(UV.x * 0.3, UV.y * 5.0)).r - 0.5;
	float head = age / SWING_SHARE * 1.15;
	float tail = (age - SWING_SHARE) / (1.0 - SWING_SHARE) * 1.25 - 0.15;
	float drawn = step(UV.x + bristle * 0.3, head) * step(tail, UV.x + bristle * 0.5);
	vec4 look = texture(picture, vec2(UV.x, 1.0 - UV.y));
	ALBEDO = get_painted(look.rgb, color.rgb);
	ALPHA = look.a * drawn * 0.95;
}
