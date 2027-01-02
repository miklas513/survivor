shader_type canvas_item;

uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec3 mist_color : source_color = vec3(0.46, 0.4, 0.68);
uniform float mist_strength = 0.2;

void fragment() {
	float drift = texture(noise, UV * vec2(1.3, 1.1) + vec2(TIME * 0.006, TIME * 0.001)).r;
	drift += texture(noise, UV * vec2(2.3, 1.9) - vec2(TIME * 0.009, TIME * 0.002)).r;
	vec2 corner = (UV - vec2(0.5, 0.52)) * vec2(1.25, 1.1);
	float outside = smoothstep(0.28, 0.6, length(corner));
	float mist = smoothstep(0.85, 1.4, drift) * mix(0.35, 1.0, outside) * mist_strength;
	float light = 1.0 - smoothstep(0.4, 1.05, length(corner)) * 0.45;
	float cover = 1.0 - (1.0 - mist) * light;
	COLOR = vec4(mist_color * mist * light / max(cover, 0.001), cover);
}
