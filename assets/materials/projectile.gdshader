shader_type spatial;
render_mode unshaded;

uniform sampler2D color_map : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D form_map : filter_linear_mipmap, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float shade = 0.55;
uniform float light = 1.75;
uniform float glow_strength = 1.5;
uniform float edge_glow = 0.35;

varying vec2 atlas;
varying mat3 pose;

void vertex() {
	atlas = CUSTOM0.xy;
	pose = mat3(VIEW_MATRIX) * MODEL_NORMAL_MATRIX;
}

void fragment() {
	vec4 look = texture(color_map, atlas);
	vec4 form = texture(form_map, atlas);
	vec3 normal = normalize(pose * (form.rgb * 2.0 - 1.0));
	vec3 up = normalize(VIEW_MATRIX[1].xyz + VIEW_MATRIX[0].xyz * 0.45);
	float lit = smoothstep(-0.5, 0.9, dot(normal, up));
	float edge = pow(1.0 - clamp(dot(normal, VIEW), 0.0, 1.0), 2.5);
	float shine = look.a * smoothstep(0.55, 1.0, dot(reflect(-VIEW, normal), up));
	vec3 color = look.rgb * tint;
	ALBEDO = color * (mix(shade, light, lit) + form.a * glow_strength + edge * edge_glow) + vec3(shine * 0.55);
}
