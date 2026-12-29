shader_type canvas_item;

#include "town_noise.gdshaderinc"

uniform vec2 size = vec2(160.0, 24.0);
uniform vec3 liquid : source_color = vec3(0.6, 0.05, 0.05);

void fragment() {
	vec2 p = UV * size;
	float swirl = fbm(vec3(p.x * 0.035, p.y * 0.16, 3.0));
	float grain = fbm(vec3(p * 0.4, 9.0));
	float body = mix(1.15, 0.5, smoothstep(0.1, 1.0, UV.y));
	vec3 color = liquid * body * (0.62 + swirl * 0.75) * (0.88 + grain * 0.24);
	float shine = smoothstep(0.10, 0.20, UV.y) * smoothstep(0.40, 0.24, UV.y);
	color += (liquid * 0.55 + 0.10) * shine * (0.5 + swirl);
	COLOR = vec4(color, 1.0);
}
