shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec4 shade : source_color = vec4(0.16, 0.24, 0.42, 0.42);

varying vec2 inside;

const float HEIGHT = 0.03;

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 root = vec3(MODEL_MATRIX[3].x, HEIGHT, MODEL_MATRIX[3].z);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(root + vec3(UV2.x, 0.0, -UV2.y) * size, 1.0);
	inside = UV * 2.0 - 1.0;
}

void fragment() {
	float angle = atan(inside.y, inside.x);
	float edge = 0.9 + sin(angle * 3.0 + 0.6) * 0.045 + sin(angle * 5.0) * 0.025;
	ALBEDO = shade.rgb;
	ALPHA = shade.a * smoothstep(edge + 0.04, edge - 0.04, length(inside));
}
