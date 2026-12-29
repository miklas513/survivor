shader_type canvas_item;

const int MAX_LIGHTS = 20;
const float GROUND_SQUASH = 1.3;
const float SMOKE_DEPTH = 0.16;

uniform vec3 lights[MAX_LIGHTS];
uniform int light_count = 0;
uniform vec2 screen_size = vec2(1280.0, 720.0);
uniform vec3 shade_color : source_color = vec3(0.022, 0.020, 0.034);
uniform float darkness = 0.88;
uniform sampler2D smoke : repeat_enable, filter_linear;

void fragment() {
	vec2 place = UV * screen_size;
	vec2 drift = place / screen_size.y;
	float wisps = texture(smoke, drift * 0.9 + vec2(TIME * 0.020, TIME * -0.012)).r * 0.6
			+ texture(smoke, drift * 2.1 - vec2(TIME * 0.030, 0.0)).r * 0.4;
	float light = 0.0;
	for (int index = 0; index < light_count; index++) {
		vec2 offset = (place - lights[index].xy) * vec2(1.0, GROUND_SQUASH);
		light = max(light, 1.0 - smoothstep(0.45, 1.0, length(offset) / max(lights[index].z, 1.0) + (wisps - 0.5) * SMOKE_DEPTH));
	}
	COLOR = vec4(shade_color * (0.7 + wisps * 0.9), darkness * (1.0 - light));
}
