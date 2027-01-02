shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec3 fill_color : source_color = vec3(0.89, 0.16, 0.30);
uniform vec3 empty_color : source_color = vec3(0.36, 0.28, 0.44);
uniform vec3 frame_color : source_color = vec3(0.106, 0.129, 0.251);
uniform vec2 frame = vec2(0.03, 0.24);

instance uniform float share = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	float wave = sin(UV.x * 17.0) * 0.05 + sin(UV.x * 41.0 + 1.3) * 0.03;
	vec2 spot = (UV + vec2(0.0, wave) - frame) / (1.0 - 2.0 * frame);
	float slant = spot.x + (spot.y - 0.5) * 0.035;
	bool is_inside = spot.x > 0.0 && spot.x < 1.0 && spot.y > 0.0 && spot.y < 1.0;
	vec3 fill = spot.y < 0.34 ? mix(fill_color, vec3(1.0), 0.28) : fill_color;
	ALBEDO = is_inside ? (slant < share ? fill : empty_color) : frame_color;
}
