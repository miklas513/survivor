uniform float lift = 0.3;

vec4 get_lifted_position(mat4 model_view, mat4 projection, vec3 vertex) {
	vec4 view = model_view * vec4(vertex, 1.0);
	vec4 lifted = projection * vec4(view.xyz - normalize(view.xyz) * lift, 1.0);
	vec4 seen = projection * view;
	seen.z = lifted.z / lifted.w * seen.w;
	return seen;
}
