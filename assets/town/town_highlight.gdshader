shader_type canvas_item;

uniform sampler2D picture : filter_linear;
uniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0);
uniform float strength = 0.0;
uniform float lift = 0.012;
uniform vec3 rim_color : source_color = vec3(1.0, 0.74, 0.34);

void fragment() {
	vec2 at = UV + vec2(0.0, lift * min(strength, 1.0));
	vec2 mask = texture(TEXTURE, at).rg;
	vec3 building = texture(picture, region.xy + at * region.zw).rgb;
	float outer_rim = smoothstep(0.02, 0.45, mask.g) * (1.0 - smoothstep(0.5, 0.62, mask.g)) * (1.0 - mask.r);
	float inner_rim = smoothstep(0.92, 0.5, mask.g) * mask.r;
	vec3 lit = building * (1.0 + 0.34 * strength) + rim_color * (inner_rim * 0.4 + 0.018) * strength;
	COLOR = vec4(mix(rim_color, lit, mask.r), max(mask.r, outer_rim * 0.75) * min(strength, 1.0));
}
