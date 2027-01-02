shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, alpha_to_coverage;

#include "drawn.gdshaderinc"
#include "brush_mask.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0, 0.5, 0.12, 0.9);
uniform float age : hint_range(0.0, 1.0) = 0.0;
uniform bool is_fire = true;

const float KINDS = 4.0;
const float FLICKER = 9.0;

void vertex() {
	vec3 root = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	float number = floor(COLOR.r * KINDS + 0.5);
	float grown = smoothstep(0.0, 0.08, age) * smoothstep(1.0, 0.72, age);
	vec2 offset = UV2 * size * vec2(mix(0.6, 1.0, grown), grown);
	POSITION = place_upright(face_camera(root, offset, INV_VIEW_MATRIX), root, VIEW_MATRIX, PROJECTION_MATRIX, INV_VIEW_MATRIX);
	float turn = is_fire ? floor(TIME * FLICKER) : 0.0;
	UV = get_cell_uv(UV, int(mod(number + turn, KINDS)) + (is_fire ? 0 : int(KINDS)));
}

void fragment() {
	vec4 look = texture(picture, UV);
	ALBEDO = get_painted(look.rgb, color.rgb);
	ALPHA = look.a;
	ALPHA_SCISSOR_THRESHOLD = EDGE;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(picture, 0));
}
