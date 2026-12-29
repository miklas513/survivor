shader_type canvas_item;

uniform sampler2D lit : filter_linear;
uniform sampler2D unlit : filter_linear;

void fragment() {
	COLOR = vec4(max(texture(lit, UV).rgb - texture(unlit, UV).rgb, vec3(0.0)), 1.0);
}
