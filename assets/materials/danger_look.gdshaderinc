instance uniform vec4 color : source_color = vec4(1.0, 0.25, 0.09, 1.0);
uniform sampler2D cracks : repeat_enable, filter_linear_mipmap;
instance uniform vec2 half_size = vec2(1.0);
instance uniform float progress : hint_range(0.0, 1.0) = 1.0;
instance uniform bool is_round = true;

varying vec2 inside;
varying vec2 place;

vec4 get_danger() {
	float crack = texture(cracks, place * 0.34).r;
	float ragged = texture(cracks, place * 0.09 + 0.4).r;
	float away = is_round ? length(inside) : abs(inside.x);
	float grown = is_round ? away : inside.y * 0.5 + 0.5;
	float rim = smoothstep(0.80 + ragged * 0.12, 0.96, away);
	float vein = smoothstep(0.24, 0.05, crack);
	float filled = smoothstep(progress + 0.02, progress - 0.02, grown);
	float front = smoothstep(0.10, 0.0, abs(grown - progress)) * step(progress, 0.995);
	float heat = clamp(rim + vein * mix(0.35, 1.0, filled) + front, 0.0, 1.0);
	vec3 scorched = color.rgb * mix(0.09, 0.30, filled);
	vec3 burning = color.rgb * 1.25 + vec3(0.25, 0.16, 0.05) * max(rim, front);
	return vec4(mix(scorched, burning, heat), mix(mix(0.50, 0.68, filled), 0.95, heat) * smoothstep(1.0, 0.985, away));
}
