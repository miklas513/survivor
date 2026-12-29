shader_type canvas_item;

#include "town_noise.gdshaderinc"

uniform vec3 ink : source_color = vec3(0.062, 0.05, 0.043);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float away = length(p);
	float stain = fbm(vec3(p * 3.0, 4.0));
	vec3 color = ink * (0.75 + stain * 0.7) * mix(1.25, 0.6, smoothstep(0.3, 1.0, away));
	COLOR = vec4(color, smoothstep(1.0, 0.96, away));
}
