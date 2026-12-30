shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 color : source_color = vec4(0.45, 0.95, 0.25, 0.6);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float crest_strength = 1.0;
uniform float age : hint_range(0.0, 1.0) = 0.0;

varying vec2 spot;

void vertex() {
	spot = VERTEX.xz;
}

void fragment() {
	float away = length(spot);
	float smoke = texture(noise, spot * 0.42 + vec2(TIME * 0.05, -TIME * 0.07)).r * 0.6 + texture(noise, spot * 1.3 - vec2(TIME * 0.09, TIME * 0.04)).r * 0.4;
	float crest = crest_strength * smoothstep(0.86, 0.965, away + (smoke - 0.5) * 0.20) * smoothstep(1.0, 0.985, away);
	float torn = smoothstep(0.38 + age * 0.20, 0.60 + age * 0.20, smoke);
	float body = COLOR.a * torn;
	float heat = clamp(crest * 0.9 + smoothstep(0.56, 0.72, smoke) * 0.75, 0.0, 1.0);
	ALBEDO = mix(color.rgb * 0.22, color.rgb * 1.15 + 0.04, heat);
	ALPHA = clamp(color.a * 1.35, 0.0, 0.92) * clamp(crest + body * 0.75, 0.0, 1.0) * (1.0 - age * age);
}
