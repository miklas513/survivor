shader_type canvas_item;

uniform float strength = 0.0;
uniform vec2 direction = vec2(1.0, 0.0);
uniform vec3 grain_color : source_color = vec3(0.74, 0.55, 0.37);
uniform vec3 cloud_color : source_color = vec3(0.36, 0.25, 0.18);
uniform sampler2D noise : repeat_enable, filter_linear;

const float MOST_COVER = 0.52;

void fragment() {
	vec2 place = UV * vec2(1.78, 1.0);
	vec2 along = normalize(direction);
	vec2 across = vec2(-along.y, along.x);
	vec2 wind_place = vec2(dot(place, along), dot(place, across));
	float sway = texture(noise, wind_place * vec2(0.3, 0.5) - vec2(TIME * 0.20, 0.0)).r - 0.5;
	vec2 bent = wind_place + vec2(0.0, sway * 0.035);
	float near = texture(noise, bent * vec2(0.55, 9.0) - vec2(TIME * 1.60, 0.0)).r;
	float far = texture(noise, bent * vec2(1.10, 21.0) - vec2(TIME * 1.10, 0.37)).r;
	float gusts = texture(noise, wind_place * vec2(0.50, 1.10) - vec2(TIME * 0.90, 0.11)).r;
	float clouds = texture(noise, wind_place * vec2(0.32, 0.55) - vec2(TIME * 0.42, TIME * 0.03)).r;
	float grains = (smoothstep(0.50, 0.90, near) * 0.34 + smoothstep(0.48, 0.90, far) * 0.24) * smoothstep(0.30, 0.62, gusts);
	float dust = 0.10 + smoothstep(0.34, 0.76, clouds) * 0.34;
	float edge = smoothstep(0.20, 0.75, length((UV - 0.5) * vec2(1.0, 1.1)));
	float cover = clamp(grains + dust, 0.0, MOST_COVER) * mix(0.72, 1.0, edge);
	COLOR = vec4(mix(cloud_color, grain_color, grains / (grains + dust)), cover * strength);
}
