shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.5, 0.15, 0.6);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float age : hint_range(0.0, 1.0) = 0.0;

varying vec3 spot;

void vertex() {
	spot = VERTEX;
}

void fragment() {
	float smoke = texture(noise, spot.xz * 0.45 + vec2(0.0, age * 0.15)).r * 0.55
			+ texture(noise, spot.xy * 0.9 + spot.z * 0.4 - vec2(0.0, age * 0.25)).r * 0.45;
	float torn = smoothstep(age * 0.55 + 0.22, age * 0.55 + 0.42, smoke);
	float soft = smoothstep(0.05, 0.75, clamp(dot(NORMAL, VIEW), 0.0, 1.0));
	float heat = smoothstep(0.42, 0.68, smoke) * (1.0 - age);
	ALBEDO = mix(color.rgb * 0.30, color.rgb * 1.25, heat);
	ALPHA = clamp(color.a * 1.5, 0.0, 0.9) * torn * soft * (1.0 - age * age);
}
