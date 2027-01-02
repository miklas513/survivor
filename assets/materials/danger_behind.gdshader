shader_type spatial;
render_mode unshaded, depth_draw_never, depth_test_disabled, shadows_disabled;
stencil_mode read, compare_equal, 1;

#include "danger_look.gdshaderinc"

uniform float cover = 0.55;

void vertex() {
	inside = VERTEX.xz / half_size;
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	reach = get_reach(MODEL_MATRIX);
}

void fragment() {
	vec4 danger = get_danger();
	ALBEDO = danger.rgb;
	ALPHA = danger.a * cover;
}
