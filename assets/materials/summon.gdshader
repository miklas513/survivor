shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

#include "lifted.gdshaderinc"
#include "ring_mark.gdshaderinc"

uniform vec3 rune_color : source_color = vec3(0.72, 0.42, 1.0);
uniform vec3 pit_color : source_color = vec3(0.15, 0.07, 0.30);
instance uniform float progress : hint_range(0.0, 1.0) = 1.0;

varying vec2 inside;

void vertex() {
	inside = UV * 2.0 - 1.0;
	POSITION = get_lifted_position(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX);
}

void fragment() {
	float away = length(inside);
	float around = atan(inside.y, inside.x) / TAU + 0.5;
	float rough = texture(noise, inside * 0.6 + floor(TIME * REDRAWS) * 0.11).r - 0.5;
	vec4 look = get_mark(inside);
	float drawn = look.a * step(around + rough * 0.1, progress * 1.5);
	float open = step(away + rough * 0.16, progress * 0.8);
	ALBEDO = mix(pit_color, get_painted(look.rgb, rune_color), drawn);
	ALPHA = max(drawn * 0.96, mix(0.18, 0.88, open) * step(away, 0.96));
}
