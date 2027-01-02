shader_type canvas_item;

uniform float strength = 0.0;
uniform vec2 direction = vec2(1.0, 0.0);
uniform vec3 light_stroke : source_color = vec3(0.98, 0.91, 0.72);
uniform vec3 dark_stroke : source_color = vec3(0.72, 0.52, 0.46);
uniform vec3 haze_color : source_color = vec3(0.90, 0.76, 0.54);
uniform sampler2D noise : repeat_enable, filter_linear;

const float HAZE = 0.22;
const float STROKE = 0.62;

float get_stroke(vec2 place, vec2 size, float speed, float from) {
	float body = texture(noise, place * size - vec2(TIME * speed, 0.0)).r;
	float bristles = texture(noise, place * size * vec2(0.7, 7.0) - vec2(TIME * speed * 0.7, 0.31)).r;
	float ragged = body + (bristles - 0.5) * 0.30;
	return smoothstep(from, from + 0.035, ragged);
}

void fragment() {
	vec2 place = UV * vec2(1.78, 1.0);
	vec2 along = normalize(direction);
	vec2 across = vec2(-along.y, along.x);
	vec2 wind_place = vec2(dot(place, along), dot(place, across));
	float sway = texture(noise, wind_place * vec2(0.3, 0.5) - vec2(TIME * 0.20, 0.0)).r - 0.5;
	vec2 bent = wind_place + vec2(0.0, sway * 0.10);
	float edge = smoothstep(0.10, 0.75, length((UV - 0.5) * vec2(1.0, 1.1)));
	float light = get_stroke(bent, vec2(0.34, 4.6), 0.95, mix(0.72, 0.60, edge));
	float dark = get_stroke(bent + 0.43, vec2(0.28, 3.4), 0.70, mix(0.74, 0.62, edge));
	float haze = HAZE * mix(0.6, 1.3, edge);
	vec3 color = mix(haze_color, dark_stroke, dark);
	color = mix(color, light_stroke, light);
	float cover = max(haze, max(light, dark * 0.8) * STROKE * mix(0.55, 1.0, edge));
	COLOR = vec4(color, cover * strength);
}
