shader_type canvas_item;

uniform float brightness = 0.78;
uniform float flicker_strength = 0.16;
uniform float saturation = 0.82;
uniform float vignette = 0.5;

void fragment() {
	vec3 color = texture(TEXTURE, UV).rgb;
	float warmth = smoothstep(0.06, 0.4, color.r - color.b);
	float phase = UV.x * 9.0;
	float flicker = 0.5 + 0.28 * sin(TIME * 2.1 + phase) + 0.22 * sin(TIME * 6.7 + phase * 1.7);
	color *= 1.0 - warmth * flicker * flicker_strength;
	vec2 corner = (UV - 0.5) * vec2(1.3, 1.15);
	color *= 1.0 - smoothstep(0.3, 1.0, length(corner)) * vignette;
	color = mix(vec3(dot(color, vec3(0.3, 0.6, 0.1))), color, saturation);
	COLOR = vec4(color * brightness, 1.0);
}
