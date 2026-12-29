shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec3 fill_color : source_color = vec3(0.72, 0.14, 0.10);
uniform vec3 frame_color : source_color = vec3(0.035, 0.028, 0.026);
uniform vec2 frame = vec2(0.025, 0.22);

instance uniform float share = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 spot = (UV - frame) / (1.0 - 2.0 * frame);
	bool is_filled = spot.x > 0.0 && spot.x < share && spot.y > 0.0 && spot.y < 1.0;
	ALBEDO = is_filled ? fill_color * mix(1.2, 0.8, spot.y) : frame_color;
}
