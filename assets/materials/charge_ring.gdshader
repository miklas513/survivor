shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

#include "lifted.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float notches = 36.0;
instance uniform vec4 ring_color : source_color = vec4(1.0);
instance uniform float progress : hint_range(0.0, 1.0) = 0.0;

varying vec2 inside;

void vertex() {
	inside = UV * 2.0 - 1.0;
	POSITION = get_lifted_position(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX);
}

void fragment() {
	float away = length(inside);
	float around = atan(inside.x, -inside.y) / TAU + 0.5;
	float smoke = texture(noise, inside * 0.8 - normalize(inside + 0.001) * TIME * 0.05).r * 0.6 + texture(noise, inside * 2.3 + vec2(TIME * 0.04)).r * 0.4;
	float edge = smoothstep(0.958, 0.972, away) * smoothstep(1.0, 0.990, away);
	float notch_length = mix(0.05, 0.09, step(0.75, fract(around * notches / 4.0)));
	float notch = smoothstep(0.16, 0.08, abs(fract(around * notches) - 0.5)) * step(0.95 - notch_length, away) * step(away, 0.965);
	float swept = step(around, progress) * step(0.001, progress);
	float reach = away + (smoke - 0.5) * 0.10;
	float filled = smoothstep(progress + 0.01, progress - 0.03, reach) * step(0.001, progress);
	float front = smoothstep(0.05, 0.0, abs(reach - progress)) * step(0.01, progress);
	float streaks = smoothstep(0.48, 0.70, smoke);
	float drawn = max(max(edge, notch) * mix(0.62, 1.0, swept), front * 0.8);
	vec3 bright = ring_color.rgb * 1.12 + 0.05;
	ALBEDO = mix(ring_color.rgb * mix(0.10, 0.75, streaks), bright, drawn);
	ALPHA = max(drawn * 0.95, max(filled * mix(0.34, 0.62, streaks), smoothstep(0.70, 0.97, away) * 0.30)) * smoothstep(1.0, 0.99, away);
}
