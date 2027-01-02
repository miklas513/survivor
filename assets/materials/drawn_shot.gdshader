shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

#include "drawn.gdshaderinc"

uniform int frames = 1;
uniform float speed = 12.0;
uniform float spin = 0.0;
uniform bool turns = false;
uniform bool is_scattered = false;
uniform bool is_flock = false;
uniform float glow = 0.0;

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float progress = -1.0;

int get_frame(int number, float age, float time) {
	if (is_scattered) {
		return number % frames;
	}
	if (is_flock) {
		return int(min(age, 0.999) * float(frames));
	}
	float share = progress >= 0.0 ? min(progress, 0.999) : fract(time * speed / float(frames));
	return int(share * float(frames));
}

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	float angle = TIME * spin;
	vec2 offset = UV2 * size;
	if (turns) {
		vec3 ahead = -normalize(MODEL_MATRIX[2].xyz);
		vec2 way = vec2(dot(ahead, INV_VIEW_MATRIX[0].xyz), dot(ahead, INV_VIEW_MATRIX[1].xyz));
		angle += atan(way.y, way.x);
		offset.y *= way.x < 0.0 ? -1.0 : 1.0;
	}
	if (is_scattered) {
		angle += atan(MODEL_MATRIX[0].y, MODEL_MATRIX[0].x);
	}
	offset = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * offset;
	vec3 foot = vec3(root.x, min(root.y, 0.0), root.z);
	POSITION = place_upright(face_camera(root, offset, INV_VIEW_MATRIX), foot, VIEW_MATRIX, PROJECTION_MATRIX, INV_VIEW_MATRIX);
	UV = get_cell_uv(UV, get_frame(INSTANCE_ID, INSTANCE_CUSTOM.x, TIME));
}

void fragment() {
	vec4 look = texture(picture, UV);
	vec3 dye = is_scattered ? COLOR.rgb : vec3(1.0);
	ALBEDO = look.rgb * tint.rgb * dye * (1.0 + glow);
	ALPHA = look.a * tint.a;
}
