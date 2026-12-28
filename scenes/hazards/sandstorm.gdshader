shader_type canvas_item;

uniform float strength = 0.0;
uniform vec2 direction = vec2(1.0, 0.0);
uniform vec3 sand_color : source_color = vec3(0.86, 0.66, 0.38);
uniform sampler2D noise : repeat_enable, filter_linear;

void fragment() {
	vec2 place = UV * vec2(1.78, 1.0);
	vec2 along = normalize(direction);
	vec2 across = vec2(-along.y, along.x);
	vec2 wind_place = vec2(dot(place, along), dot(place, across));
	float streaks = texture(noise, wind_place * vec2(0.35, 2.6) - vec2(TIME * 0.9, 0.0)).r;
	float clouds = texture(noise, wind_place * vec2(0.5, 0.7) - vec2(TIME * 0.45, TIME * 0.03)).r;
	float dust = smoothstep(0.52, 0.75, streaks) * 0.4 + smoothstep(0.35, 0.8, clouds) * 0.35;
	COLOR = vec4(sand_color, clamp(dust + 0.08, 0.0, 0.6) * strength);
}
