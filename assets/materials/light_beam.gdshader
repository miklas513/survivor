shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float height = 16.0;
uniform float full_until = 0.30;
uniform float clear_until = 5.0;
instance uniform vec4 beam_color : source_color = vec4(1.0);
instance uniform float strength = 1.0;

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float up = 1.0 - UV.y;
	float meters = up * height;
	float drift = texture(noise, vec2(UV.x * 2.0 + TIME * 0.015, meters * 0.06 - TIME * 0.09)).r;
	float strand = texture(noise, vec2(UV.x * 7.0 + drift * 0.35, meters * 0.025 - TIME * 0.05)).r;
	float veil = smoothstep(0.30, 0.68, strand) * smoothstep(0.15, 0.85, facing);
	float core = smoothstep(0.955, 1.0, facing + (drift - 0.5) * 0.030);
	float fade = 1.0 - smoothstep(full_until, 1.0, up);
	float rising = texture(noise, vec2(UV.x * 9.0, meters * 0.55 - TIME * 0.55)).r;
	float spark = smoothstep(0.70, 0.76, rising) * smoothstep(0.35, 0.8, facing);
	float light = clamp(core * 0.85 + spark * 0.9, 0.0, 1.0);
	ALBEDO = mix(beam_color.rgb * mix(0.45, 1.0, strand), mix(beam_color.rgb, vec3(1.0), 0.45), light);
	float clear_foot = mix(0.22, 1.0, smoothstep(clear_until * 0.45, clear_until, meters));
	ALPHA = clamp(veil * 0.34 + core * 0.62 + spark * 0.65, 0.0, 0.92) * fade * clear_foot * strength;
}
