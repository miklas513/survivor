shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

#include "brush_mask.gdshaderinc"

uniform vec4 color : source_color = vec4(0.62, 0.86, 1.0, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float age : hint_range(0.0, 1.0) = 0.0;

const float REDRAWS = 4.0;

void fragment() {
	float redraw = floor(age * REDRAWS);
	float bend = (texture(noise, vec2(UV.y * 0.3, 0.3 + redraw * 0.27)).r - 0.5) * 0.7;
	float swell = 0.75 + texture(noise, vec2(UV.y * 0.4, 0.7 + redraw * 0.31)).r * 0.5;
	float thin = swell * mix(0.7, 1.0, COLOR.a) * (1.0 - age * 0.6);
	float away = abs(UV.x + bend) / thin;
	float soft = fwidth(away);
	float body = smoothstep(0.50 + soft, 0.50, away);
	float core = smoothstep(0.17 + soft, 0.17, away);
	ALBEDO = mix(mix(INK, mix(color.rgb, accent, 0.35), body), vec3(0.95, 1.0, 1.0), core);
	float broken = step(age * 0.8, texture(noise, vec2(UV.y * 1.3, 0.9)).r + 0.25);
	ALPHA = smoothstep(0.72 + soft, 0.72, away) * broken;
}
