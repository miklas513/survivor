shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 color : source_color = vec4(0.62, 0.86, 1.0, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float age : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float across = UV.x + (texture(noise, vec2(UV.y * 0.9, 0.3)).r - 0.5) * 0.55 + (texture(noise, vec2(UV.y * 3.1, 0.7)).r - 0.5) * 0.30;
	float away = abs(across);
	float power = COLOR.a;
	float core = smoothstep(0.20, 0.07, away / mix(0.55, 1.0, power)) * step(age, 0.75);
	float glow = pow(clamp(1.0 - away, 0.0, 1.0), 2.4) * smoothstep(1.0, 0.8, abs(UV.x));
	float flicker = 0.72 + 0.28 * step(0.35, fract(age * 6.0));
	ALBEDO = mix(color.rgb * mix(0.12, 0.85, smoothstep(0.1, 0.6, glow)), mix(color.rgb, vec3(1.0), 0.78), core);
	ALPHA = color.a * max(core, min(glow * 1.5, 0.72)) * mix(0.45, 1.0, power) * flicker * (1.0 - age * age);
}
