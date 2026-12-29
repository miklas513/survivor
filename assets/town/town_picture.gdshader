shader_type canvas_item;

uniform sampler2D light_picture : filter_linear;
uniform sampler2D depth_picture : filter_linear;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec3 mist_color : source_color = vec3(0.23, 0.29, 0.35);
uniform float mist_strength = 0.17;
uniform float flicker_strength = 0.3;
uniform float banner_sway = 0.0014;

void fragment() {
	vec2 depth = texture(depth_picture, UV).rg;
	vec2 at = UV;
	at.x += depth.g * sin(TIME * 1.4 + UV.y * 46.0 + UV.x * 25.0) * banner_sway;
	vec3 color = texture(TEXTURE, at).rgb;
	vec3 light = texture(light_picture, at).rgb;

	float phase = texture(noise, UV * vec2(3.1, 1.7)).r * 60.0;
	float flicker = 0.5 + 0.28 * sin(TIME * 1.9 + phase) + 0.22 * sin(TIME * 6.3 + phase * 1.7);
	color -= light * flicker * flicker_strength;

	float drift = texture(noise, UV * vec2(1.3, 2.6) + vec2(TIME * 0.007, 0.0)).r;
	drift += texture(noise, UV * vec2(2.3, 4.1) - vec2(TIME * 0.011, TIME * 0.002)).r;
	float far = smoothstep(0.5, 0.66, depth.r) * (1.0 - smoothstep(0.97, 1.0, depth.r));
	float low = smoothstep(0.24, 0.42, UV.y) * (1.0 - smoothstep(0.66, 0.8, UV.y));
	float ground = smoothstep(0.78, 0.98, UV.y) * 0.4;
	color = mix(color, mist_color, smoothstep(0.75, 1.35, drift) * (far * low + ground) * mist_strength);

	vec2 corner = (UV - vec2(0.5, 0.52)) * vec2(1.25, 1.1);
	color *= 1.0 - smoothstep(0.3, 1.0, length(corner)) * 0.6;
	COLOR = vec4(color, 1.0);
}
