shader_type canvas_item;

const int MAX_LIGHTS = 20;
const float GROUND_SQUASH = 1.3;
const float BRUSH_DEPTH = 0.20;
const float STEPS = 3.0;
const float STEP_BLUR = 0.07;

uniform vec3 lights[MAX_LIGHTS];
uniform int light_count = 0;
uniform vec2 screen_size = vec2(1280.0, 720.0);
uniform vec3 shade_color : source_color = vec3(0.075, 0.062, 0.19);
uniform float darkness = 0.88;
uniform sampler2D smoke : repeat_enable, filter_linear;

float get_brush(vec2 place) {
	vec2 along = vec2(place.x * 0.94 + place.y * 0.34, place.y * 0.94 - place.x * 0.34);
	return texture(smoke, along * vec2(0.55, 3.4) + vec2(TIME * 0.008, 0.0)).r * 0.65
			+ texture(smoke, along * vec2(1.3, 8.0) + 0.3).r * 0.35;
}

float paint_in_steps(float light) {
	float scaled = light * STEPS;
	float level = floor(scaled);
	return (level + smoothstep(1.0 - STEP_BLUR * STEPS, 1.0, scaled - level)) / STEPS;
}

void fragment() {
	vec2 place = UV * screen_size;
	float brush = get_brush(place / screen_size.y);
	float light = 0.0;
	for (int index = 0; index < light_count; index++) {
		vec2 offset = (place - lights[index].xy) * vec2(1.0, GROUND_SQUASH);
		light = max(light, 1.0 - smoothstep(0.45, 1.0, length(offset) / max(lights[index].z, 1.0) + (brush - 0.5) * BRUSH_DEPTH));
	}
	COLOR = vec4(shade_color * (0.85 + brush * 0.3), darkness * (1.0 - paint_in_steps(light)));
}
