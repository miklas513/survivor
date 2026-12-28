shader_type canvas_item;

const int MAX_LIGHTS = 12;
const float GROUND_SQUASH = 1.3;

uniform vec3 lights[MAX_LIGHTS];
uniform int light_count = 0;
uniform vec2 screen_size = vec2(1280.0, 720.0);
uniform vec3 shade_color : source_color = vec3(0.03, 0.015, 0.06);
uniform float darkness = 0.93;

void fragment() {
	vec2 place = UV * screen_size;
	float light = 0.0;
	for (int index = 0; index < light_count; index++) {
		vec2 offset = (place - lights[index].xy) * vec2(1.0, GROUND_SQUASH);
		light = max(light, 1.0 - smoothstep(0.45, 1.0, length(offset) / max(lights[index].z, 1.0)));
	}
	COLOR = vec4(shade_color, darkness * (1.0 - light));
}
