shader_type spatial;
render_mode unshaded;

uniform float shade = 0.42;
uniform float light = 1.12;
uniform float saturation = 0.82;
uniform float edge_glow = 0.55;

varying vec3 paint;

void vertex() {
	paint = pow(COLOR.rgb, vec3(2.2));
}

void fragment() {
	vec3 up = normalize(VIEW_MATRIX[1].xyz + VIEW_MATRIX[0].xyz * 0.45);
	float lit = smoothstep(-0.5, 0.9, dot(NORMAL, up));
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	vec3 color = mix(vec3(dot(paint, vec3(0.3, 0.55, 0.15))), paint, saturation);
	ALBEDO = color * (mix(shade, light, lit) + edge * edge_glow);
}
