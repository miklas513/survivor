shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

uniform sampler2D cracks : repeat_enable, filter_linear_mipmap;
uniform vec3 rune_color : source_color = vec3(0.62, 0.72, 0.50);
uniform vec3 pit_color : source_color = vec3(0.020, 0.026, 0.018);
uniform float glyphs = 18.0;
uniform float lift = 0.45;
instance uniform float progress : hint_range(0.0, 1.0) = 1.0;

varying vec2 inside;

float get_line(vec2 p, vec2 a, vec2 b, float width) {
	vec2 way = b - a;
	float share = clamp(dot(p - a, way) / dot(way, way), 0.0, 1.0);
	return smoothstep(width, width * 0.35, length(p - a - way * share));
}

void vertex() {
	inside = UV * 2.0 - 1.0;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 lifted = PROJECTION_MATRIX * vec4(view.xyz - normalize(view.xyz) * lift, 1.0);
	POSITION = PROJECTION_MATRIX * view;
	POSITION.z = lifted.z / lifted.w * POSITION.w;
}

void fragment() {
	float away = length(inside);
	float around = atan(inside.y, inside.x) / TAU + 0.5;
	float smoke = texture(cracks, inside * 0.55 + vec2(TIME * 0.05, -TIME * 0.08)).r;
	float worn = 0.55 + 0.45 * smoothstep(0.10, 0.45, texture(cracks, inside * 0.9 + 0.3).r);
	float drawn = smoothstep(progress * 1.5 + 0.02, progress * 1.5 - 0.02, around);
	float ring = max(smoothstep(0.030, 0.010, abs(away - 0.93)), smoothstep(0.020, 0.006, abs(away - 0.70)));
	float star = 0.0;
	for (int corner = 0; corner < 7; corner++) {
		float from = TAU * float(corner) / 7.0;
		float to = TAU * float(corner + 3) / 7.0;
		star = max(star, get_line(inside, vec2(cos(from), sin(from)) * 0.70, vec2(cos(to), sin(to)) * 0.70, 0.020));
	}
	float cell = around * glyphs;
	float pick = fract(sin(floor(cell) * 12.9898) * 437.585);
	vec2 rune = vec2(fract(cell) - 0.5, (away - 0.815) * 6.6);
	float glyph = max(smoothstep(0.09, 0.04, abs(rune.x + 0.12)) * step(abs(rune.y), 0.40), smoothstep(0.10, 0.04, abs(rune.y - rune.x * mix(-1.8, 1.8, pick))) * step(abs(rune.x), 0.24));
	float runes = max(max(ring, glyph), star * 0.75) * drawn * worn;
	float open = smoothstep(progress * 0.72 + 0.03, progress * 0.72 - 0.10, away + (smoke - 0.3) * 0.22);
	float pulse = 0.78 + 0.22 * sin(TIME * 7.0);
	ALBEDO = mix(pit_color + rune_color * smoothstep(0.30, 0.02, smoke) * 0.16 * open, rune_color * pulse, runes);
	ALPHA = max(runes * 0.95, mix(0.46, 0.88, open)) * smoothstep(1.0, 0.95, away);
}
