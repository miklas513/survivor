shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "drawn.gdshaderinc"
#include "brush_mask.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0, 0.5, 0.15, 0.6);
uniform float age : hint_range(0.0, 1.0) = 0.0;
uniform int frames = 6;

const float PICTURE_SHARE = 1.0435;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	vec2 offset = VERTEX.xy * length(MODEL_MATRIX[0].xyz) * PICTURE_SHARE;
	vec3 foot = vec3(root.x, 0.0, root.z);
	POSITION = place_upright(face_camera(root, offset, INV_VIEW_MATRIX), foot, VIEW_MATRIX, PROJECTION_MATRIX, INV_VIEW_MATRIX);
	UV = get_cell_uv(UV, min(int(age * float(frames)), frames - 1));
}

void fragment() {
	vec4 look = texture(picture, UV);
	ALBEDO = get_painted(look.rgb, color.rgb);
	ALPHA = look.a * 0.95;
}
