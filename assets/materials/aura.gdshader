shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.62, 0.2, 1.0);
uniform sampler2D cracks : repeat_enable, filter_linear_mipmap;
uniform float strength = 0.75;
uniform float turn_speed = 0.35;
uniform float glyphs = 14.0;

varying vec2 inside;

void vertex() {
	inside = UV * 2.0 - 1.0;
}

void fragment() {
	float away = length(inside);
	float around = atan(inside.y, inside.x) / TAU;
	float embers = texture(cracks, vec2(around * 3.0, away * 0.8 - TIME * 0.10)).r;
	float ring = smoothstep(0.055, 0.0, abs(away - 0.90)) + 0.55 * smoothstep(0.03, 0.0, abs(away - 0.66));
	float cell = around * glyphs + TIME * turn_speed;
	vec2 rune = vec2(fract(cell) - 0.5, (away - 0.78) * 7.0);
	float mirrored = step(0.5, fract(floor(cell) * 0.37 + 0.2));
	rune.x *= mix(-1.0, 1.0, mirrored);
	float stem = smoothstep(0.07, 0.02, abs(rune.x + 0.10)) * step(abs(rune.y), 0.42);
	float arm = smoothstep(0.08, 0.02, abs(rune.y - rune.x * 1.5)) * step(abs(rune.x), 0.22);
	float glyph = max(stem, arm);
	float haze = smoothstep(0.35, 0.95, away) * smoothstep(1.0, 0.92, away) * (0.10 + 0.30 * smoothstep(0.45, 0.10, embers));
	float pulse = 0.82 + 0.18 * sin(TIME * 2.4);
	ALBEDO = color.rgb;
	ALPHA = clamp((ring * (0.45 + embers) + glyph * 0.8 + haze) * pulse * strength, 0.0, 1.0) * smoothstep(1.0, 0.96, away);
}
