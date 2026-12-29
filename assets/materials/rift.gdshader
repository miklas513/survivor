shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, blend_premul_alpha;

uniform vec3 color : source_color = vec3(0.80, 0.34, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

void fragment() {
	vec2 inside = UV * 2.0 - 1.0;
	float away = length(inside);
	float around = atan(inside.y, inside.x) / TAU;
	float depth = 0.35 / max(away, 0.05);
	float swirl = around + depth * 0.28;
	float arms = texture(noise, vec2(swirl * 3.0, depth * 0.35 + TIME * 0.22)).r * 0.6
			+ texture(noise, vec2(swirl * 5.0 + 0.4, depth * 0.8 + TIME * 0.35)).r * 0.4;
	float ragged = 0.93 + (texture(noise, vec2(around * 4.0, TIME * 0.05)).r - 0.5) * 0.22;
	float mouth = smoothstep(ragged, ragged - 0.05, away);
	float rim = smoothstep(0.16, 0.0, abs(away - ragged + 0.05));
	float light = smoothstep(0.46, 0.80, arms) * smoothstep(0.05, 0.6, away) + rim * 0.9;
	vec3 deep = color * 0.05;
	ALBEDO = (deep + color * light + vec3(0.6) * pow(light, 4.0) * 0.5) * mouth + color * pow(clamp(1.0 - away, 0.0, 1.0), 6.0) * mouth;
	ALPHA = mouth;
}
