instance uniform vec4 color : source_color = vec4(1.0, 0.353, 0.18, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform vec2 half_size = vec2(1.0);
instance uniform float progress : hint_range(0.0, 1.0) = 1.0;
instance uniform bool is_round = true;

varying vec2 inside;
varying vec2 place;
varying flat vec2 reach;

const vec3 INK = vec3(0.011, 0.014, 0.051);
const float INK_WIDTH = 0.06;
const float RIM_WIDTH = 0.20;
const float HATCH_GAP = 0.42;

vec2 get_reach(mat4 model) {
	return half_size * vec2(length(model[0].xyz), length(model[2].xyz));
}

vec4 get_danger() {
	float rough = texture(noise, place * 0.21).r - 0.5;
	float fine = texture(noise, place * 0.9 + 0.4).r - 0.5;
	vec2 gap = (vec2(1.0) - abs(inside)) * reach;
	float edge = is_round ? (1.0 - length(inside)) * reach.x : min(gap.x, gap.y);
	float soft = max(fwidth(edge), 0.001);
	float grown = is_round ? length(inside) : inside.y * 0.5 + 0.5;
	float ragged = grown + (rough * 0.35 + fine * 0.12) / max(is_round ? reach.x : reach.y * 2.0, 0.5);
	float filled = step(ragged, progress);
	float size = min(reach.x, reach.y);
	float rim_width = min(RIM_WIDTH, size * 0.28) * (1.0 + rough * 0.9 + fine * 0.6);
	float ink = smoothstep(INK_WIDTH + soft, INK_WIDTH, edge);
	float rim = smoothstep(rim_width + INK_WIDTH + soft, rim_width + INK_WIDTH, edge);
	float across = abs(fract((place.x + place.y * 1.3) / HATCH_GAP + rough * 0.7) - 0.5) * 2.0;
	float hatch = step(across, 0.34 + fine * 0.8) * filled;
	float front = step(abs(ragged - progress) * (is_round ? reach.x : reach.y * 2.0), 0.07) * step(progress, 0.995);
	vec3 bright = mix(color.rgb, vec3(1.0, 0.80, 0.42), 0.55);
	vec3 paint = mix(mix(color.rgb * mix(0.85, 0.92, filled), color.rgb, hatch), color.rgb, rim);
	paint = mix(mix(paint, bright, front * (1.0 - rim)), INK, ink);
	float opacity = mix(mix(0.36, 0.52, filled), 0.80, hatch);
	opacity = mix(max(opacity, front * 0.95), 0.97, max(rim, ink));
	return vec4(paint, opacity * smoothstep(0.0, soft, edge));
}
