uniform sampler2D picture : source_color, repeat_disable, filter_linear_mipmap;
uniform ivec2 cells = ivec2(1, 1);
uniform float layer = 0.0;

const float GROUND_GAP = 0.01;
const float LAYER_GAP = 0.004;
const float EDGE = 0.5;

vec2 get_cell_uv(vec2 inside, int frame) {
	vec2 size = 1.0 / vec2(cells);
	return (vec2(float(frame % cells.x), float(frame / cells.x)) + inside) * size;
}

vec3 stand_up(vec3 spot, vec3 root, vec3 eye, vec3 ahead) {
	vec3 ray = spot - eye;
	float reach = dot(root - eye, ahead) / max(dot(ray, ahead), 0.001);
	vec3 upright = eye + ray * reach;
	if (upright.y < root.y - 0.001 && ray.y < -0.001) {
		upright = eye + ray * ((root.y + GROUND_GAP - eye.y) / ray.y);
	}
	return upright;
}

vec3 get_upright_spot(vec3 spot, vec3 root, vec3 eye) {
	vec3 ahead = normalize(vec3(root.x - eye.x, 0.0, root.z - eye.z) + vec3(0.0, 0.0, 0.0001));
	return stand_up(spot, root, eye, ahead);
}

vec3 face_camera(vec3 root, vec2 offset, mat4 camera) {
	return root + camera[0].xyz * offset.x + camera[1].xyz * offset.y;
}

vec4 place_upright(vec3 spot, vec3 root, mat4 view, mat4 projection, mat4 camera) {
	vec3 eye = camera[3].xyz;
	vec3 ahead = normalize(vec3(-camera[2].x, 0.0, -camera[2].z) + vec3(0.0, 0.0, -0.0001));
	vec3 upright = stand_up(spot, root, eye, ahead);
	upright += normalize(eye - upright) * (layer + 1.0) * LAYER_GAP;
	vec4 seen = projection * view * vec4(spot, 1.0);
	vec4 sorted = projection * view * vec4(upright, 1.0);
	seen.z = sorted.z / sorted.w * seen.w;
	return seen;
}
