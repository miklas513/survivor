shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

#include "lifted.gdshaderinc"
#include "ring_mark.gdshaderinc"

uniform float backing = 0.18;
instance uniform vec4 ring_color : source_color = vec4(1.0);

varying vec2 inside;

void vertex() {
	inside = UV * 2.0 - 1.0;
	POSITION = get_lifted_position(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX);
}

void fragment() {
	vec4 look = get_mark(inside);
	float back = step(length(inside), 0.95) * backing;
	ALBEDO = mix(INK, get_painted(look.rgb, ring_color.rgb), look.a);
	ALPHA = max(look.a * 0.95, back) * ring_color.a;
}
