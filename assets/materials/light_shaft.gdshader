shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 light_color : source_color = vec3(0.62, 0.74, 0.78);
uniform float strength = 0.13;
uniform float drift_speed = 0.16;

varying float place;

float get_streaks(float across, float time) {
	return 0.55 + 0.25 * sin(across * 19.0 + time) + 0.20 * sin(across * 43.0 - time * 1.7);
}

void vertex() {
	place = MODEL_MATRIX[3].x * 0.37 + MODEL_MATRIX[3].z * 0.61;
}

void fragment() {
	float time = TIME * drift_speed * TAU + place;
	float sides = smoothstep(0.0, 0.32, UV.x) * smoothstep(1.0, 0.68, UV.x);
	float ends = smoothstep(0.0, 0.45, UV.y) * smoothstep(1.0, 0.72, UV.y);
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float breathing = 0.8 + 0.2 * sin(time * 0.7);
	ALBEDO = light_color * strength * sides * ends * facing * breathing * get_streaks(UV.x, time);
}
