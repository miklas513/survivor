shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;

instance uniform vec4 beam_color : source_color = vec4(1.0);
instance uniform float strength = 1.0;

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float core = smoothstep(0.72, 1.0, facing);
	float fade = smoothstep(0.0, 0.75, UV.y);
	float shimmer = 0.92 + 0.08 * sin(UV.y * 26.0 + TIME * 6.0);
	vec3 color = mix(beam_color.rgb, vec3(1.0), core * 0.3);
	ALBEDO = color * (0.22 * facing + 0.6 * core) * fade * shimmer * strength;
}
