instance uniform float walk_phase = 0.0;

uniform float bob_height = 0.05;
uniform float flaps_per_stride = 2.0;

mat2 rotation(float angle) {
	return mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
}

mat3 around_side_axis(float angle) {
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(angle), sin(angle)), vec3(0.0, -sin(angle), cos(angle)));
}

mat3 around_front_axis(float angle) {
	return mat3(vec3(cos(angle), sin(angle), 0.0), vec3(-sin(angle), cos(angle), 0.0), vec3(0.0, 0.0, 1.0));
}

const float DEPTH_STEP = 0.02;
const float DEPTH_STRIDE = 8.0;

vec2 unpack_step(float packed) {
	float steps = floor((packed + 1.0) / DEPTH_STRIDE);
	return vec2(packed - steps * DEPTH_STRIDE, steps * DEPTH_STEP);
}
