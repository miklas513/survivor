shader_type canvas_item;

uniform sampler2D light_picture : filter_linear;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec3 mist_color : source_color = vec3(0.46, 0.4, 0.68);
uniform float mist_strength = 0.2;
uniform float flicker_strength = 0.3;

void fragment() {
	vec3 color = texture(TEXTURE, UV).rgb;
	vec3 light = texture(light_picture, UV).rgb;

	float phase = texture(noise, UV * vec2(3.1, 1.7)).r * 60.0;
	float flicker = 0.5 + 0.28 * sin(TIME * 1.9 + phase) + 0.22 * sin(TIME * 6.3 + phase * 1.7);
	color -= light * flicker * flicker_strength;

	float drift = texture(noise, UV * vec2(1.3, 1.1) + vec2(TIME * 0.006, TIME * 0.001)).r;
	drift += texture(noise, UV * vec2(2.3, 1.9) - vec2(TIME * 0.009, TIME * 0.002)).r;
	vec2 corner = (UV - vec2(0.5, 0.52)) * vec2(1.25, 1.1);
	float outside = smoothstep(0.28, 0.6, length(corner));
	color = mix(color, mist_color, smoothstep(0.85, 1.4, drift) * mix(0.35, 1.0, outside) * mist_strength);

	color *= 1.0 - smoothstep(0.4, 1.05, length(corner)) * 0.45;
	COLOR = vec4(color, 1.0);
}
