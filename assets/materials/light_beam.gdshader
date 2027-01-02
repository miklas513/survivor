shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float height = 16.0;
uniform float full_until = 0.30;
uniform float clear_until = 5.0;
instance uniform vec4 beam_color : source_color = vec4(1.0);
instance uniform float strength = 1.0;

const float REDRAWS = 6.0;

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float up = 1.0 - UV.y;
	float meters = up * height;
	float redraw = floor(TIME * REDRAWS) / REDRAWS;
	float strand = texture(noise, vec2(UV.x * 5.0, meters * 0.03 - redraw * 0.10)).r;
	float torn = up * 0.5 + 0.34;
	float body = step(torn, strand + facing * 0.34);
	float core = step(torn + 0.16, strand * 0.6 + facing * 0.5);
	float fade = 1.0 - smoothstep(full_until, 1.0, up);
	float clear_foot = mix(0.3, 1.0, smoothstep(clear_until * 0.45, clear_until, meters));
	ALBEDO = mix(beam_color.rgb, mix(beam_color.rgb, vec3(1.0), 0.6), core);
	ALPHA = mix(0.34, 0.72, core) * body * fade * clear_foot * strength;
}
