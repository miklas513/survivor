shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.3, 0.1, 0.2);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

varying vec3 spot;

void vertex() {
	spot = VERTEX;
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float smoke = texture(noise, spot.xy * 0.5 + vec2(spot.z * 0.4, -TIME * 0.35)).r;
	float wisps = smoothstep(0.36, 0.70, smoke);
	ALBEDO = color.rgb * (pow(facing, 3.0) * 1.3 + wisps * facing * 0.9);
	ALPHA = color.a * 1.2 * smoothstep(0.10, 0.9, facing);
}
