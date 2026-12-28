shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

instance uniform vec4 beacon_color : source_color = vec4(1.0);

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float core = smoothstep(0.55, 1.0, facing);
	float fade = 1.0 - smoothstep(0.35, 1.0, 1.0 - UV.y);
	float flow = 0.9 + 0.1 * sin(UV.y * 30.0 + TIME * 5.0);
	ALBEDO = mix(beacon_color.rgb, vec3(1.0), core * 0.25);
	ALPHA = mix(0.2, 0.75, core) * smoothstep(0.0, 0.35, facing) * fade * flow;
}
