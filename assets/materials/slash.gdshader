shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 color : source_color = vec4(0.88, 0.95, 1.0, 0.9);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float age : hint_range(0.0, 1.0) = 0.0;

const float SWING_SHARE = 0.55;

void fragment() {
	float along = UV.x;
	float out_share = COLOR.a;
	float head = min(age / SWING_SHARE, 1.0);
	float passed = smoothstep(head + 0.02, head - 0.02, along);
	float behind = clamp(head - along, 0.0, 1.0);
	float scratch = texture(noise, vec2(along * 0.45 + 0.2, out_share * 2.6)).r * 0.6 + texture(noise, vec2(along * 0.9, out_share * 7.0)).r * 0.4;
	float torn = smoothstep(0.36 + age * 0.22, 0.52 + age * 0.22, scratch + out_share * 0.16);
	float edge = smoothstep(0.88, 0.955, out_share + (scratch - 0.5) * 0.05) * smoothstep(1.0, 0.985, out_share);
	float body = smoothstep(0.0, 0.85, out_share) * torn;
	float glint = smoothstep(0.16, 0.0, behind) * passed;
	float ends = smoothstep(0.0, 0.03, along) * smoothstep(1.0, 0.97, along);
	ALBEDO = mix(color.rgb * mix(0.30, 0.80, scratch), mix(color.rgb, vec3(1.0), 0.35), clamp(edge + glint * 0.6, 0.0, 1.0));
	ALPHA = color.a * clamp(edge + body * mix(0.50, 0.85, glint), 0.0, 1.0) * passed * ends * (1.0 - smoothstep(0.55, 1.0, age));
}
