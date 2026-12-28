shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

instance uniform vec4 beacon_color : source_color = vec4(1.0);

float band(float distance_to_center, float middle, float width) {
	return 1.0 - smoothstep(0.0, width, abs(distance_to_center - middle));
}

void fragment() {
	float reach = length(UV - vec2(0.5)) * 2.0;
	float wave = fract(TIME * 0.45);
	float glow = smoothstep(0.35, 0.8, reach) * (1.0 - smoothstep(0.8, 1.0, reach)) * 0.45;
	float rim = band(reach, 0.8, 0.045);
	float pulse = band(reach, wave, 0.05) * (1.0 - wave) * 0.7;
	ALBEDO = mix(beacon_color.rgb, vec3(1.0), rim * 0.35);
	ALPHA = clamp(glow + rim * 0.9 + pulse, 0.0, 0.95) * (1.0 - step(1.0, reach));
}
