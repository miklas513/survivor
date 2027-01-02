shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;

#include "ring_mark.gdshaderinc"

uniform vec4 color : source_color = vec4(0.62, 0.45, 0.95, 1.0);
uniform float strength = 0.75;

varying vec2 inside;

void vertex() {
	inside = UV * 2.0 - 1.0;
}

void fragment() {
	vec4 look = get_mark(inside);
	float back = step(length(inside), 0.94) * 0.14;
	ALBEDO = mix(color.rgb * 0.3, get_painted(look.rgb, color.rgb), look.a);
	ALPHA = max(look.a, back) * clamp(strength, 0.0, 1.0);
}
