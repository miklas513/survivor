shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

#include "drawn.gdshaderinc"

uniform int frames = 1;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	vec3 side = MODEL_MATRIX[0].xyz;
	float size = length(side);
	float angle = atan(side.z, side.x);
	vec2 offset = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * UV2 * size;
	POSITION = place_upright(face_camera(root, offset, INV_VIEW_MATRIX), root, VIEW_MATRIX, PROJECTION_MATRIX, INV_VIEW_MATRIX);
	UV = get_cell_uv(UV, INSTANCE_ID % frames);
}

void fragment() {
	vec4 look = texture(picture, UV);
	ALBEDO = look.rgb;
	ALPHA = look.a;
	ALPHA_SCISSOR_THRESHOLD = EDGE;
}
