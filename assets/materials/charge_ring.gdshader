shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

#include "lifted.gdshaderinc"
#include "ring_mark.gdshaderinc"

instance uniform vec4 ring_color : source_color = vec4(1.0);
instance uniform float progress : hint_range(0.0, 1.0) = 0.0;

varying vec2 inside;

void vertex() {
	inside = UV * 2.0 - 1.0;
	POSITION = get_lifted_position(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX);
}

void fragment() {
	float away = length(inside);
	float rough = texture(noise, inside * 0.6).r - 0.5;
	float around = atan(inside.x, -inside.y) / TAU + 0.5;
	float swept = step(around + rough * 0.02, progress) * step(0.001, progress);
	float streaks = step(0.5, texture(noise, vec2(away * 3.0, around * 2.0)).r);
	float fill = swept * step(away, 0.95) * mix(0.34, 0.55, streaks);
	vec4 look = get_mark(inside);
	vec3 paint = get_painted(look.rgb, mix(ring_color.rgb, vec3(1.0), swept * 0.35));
	ALBEDO = mix(mix(INK, ring_color.rgb, swept), paint, look.a);
	ALPHA = max(look.a * 0.95, max(fill, step(away, 0.95) * 0.14)) * ring_color.a;
}
