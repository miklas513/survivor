shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, alpha_to_coverage;

#include "drawn.gdshaderinc"

void vertex() {
	vec3 root = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (COLOR.r > 0.5) {
		POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(root + vec3(UV2.x, 0.015, -UV2.y), 1.0);
	} else {
		POSITION = place_upright(face_camera(root, UV2, INV_VIEW_MATRIX), root, VIEW_MATRIX, PROJECTION_MATRIX, INV_VIEW_MATRIX);
	}
}

void fragment() {
	vec4 look = texture(picture, UV);
	ALBEDO = look.rgb;
	ALPHA = look.a;
	ALPHA_SCISSOR_THRESHOLD = EDGE;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(picture, 0));
}
