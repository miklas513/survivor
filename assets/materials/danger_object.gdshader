shader_type spatial;
render_mode unshaded, depth_draw_never, depth_test_disabled, shadows_disabled;
stencil_mode read, compare_equal, 1;

#include "danger_look.gdshaderinc"

instance uniform vec3 object_size = vec3(1.6, 2.0, 1.6);
uniform float cover = 0.75;
uniform float object_cover = 0.14;

varying vec3 eye;
varying vec3 spot;

vec3 get_local(vec3 world, mat4 model) {
	vec3 away = world - model[3].xyz;
	return vec3(dot(away, normalize(model[0].xyz)), away.y, dot(away, normalize(model[2].xyz)));
}

bool is_on_object() {
	vec3 half_box = object_size * vec3(0.5, 1.0, 0.5);
	vec3 way = spot - eye + vec3(0.00001);
	vec3 first = (-half_box - eye) / way;
	vec3 second = (half_box - eye) / way;
	vec3 near = min(first, second);
	vec3 far = max(first, second);
	return max(near.x, max(near.y, near.z)) < min(far.x, min(far.y, far.z));
}

void vertex() {
	inside = VERTEX.xz / half_size;
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	reach = get_reach(MODEL_MATRIX);
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	spot = get_local(world, MODEL_MATRIX);
	eye = get_local(CAMERA_POSITION_WORLD, MODEL_MATRIX);
}

void fragment() {
	vec4 danger = get_danger();
	ALBEDO = danger.rgb;
	ALPHA = danger.a * (is_on_object() ? object_cover : cover);
}
