shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_opaque, cull_disabled, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.5, 0.12, 0.9);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float age : hint_range(0.0, 1.0) = 0.0;
uniform bool is_fire = true;

varying vec3 spot;

void vertex() {
	spot = VERTEX;
	if (is_fire) {
		VERTEX.xz += vec2(sin(TIME * 7.0 + VERTEX.x * 9.0), cos(TIME * 6.0 + VERTEX.z * 9.0)) * 0.10 * COLOR.r * COLOR.r;
	}
}

void fragment() {
	float up = COLOR.r;
	float facing = abs(dot(normalize(NORMAL), VIEW));
	if (is_fire) {
		float licks = texture(noise, vec2(spot.x * 1.4 + spot.z * 1.1, spot.y * 0.35 - TIME * 0.6)).r;
		float heat = clamp(1.08 - up * 0.88 + (licks - 0.5) * 1.1 - age * 0.55, 0.0, 1.0);
		ALBEDO = mix(mix(color.rgb * 0.16, color.rgb, smoothstep(0.10, 0.50, heat)), mix(color.rgb, vec3(1.0, 0.94, 0.72), 0.72), smoothstep(0.78, 1.0, heat) * 0.8);
		ALPHA = color.a * smoothstep(0.06, 0.22, heat) * smoothstep(0.05, 0.4, facing);
	} else {
		float grain = texture(noise, vec2(spot.x * 2.6 + spot.z * 2.1, spot.y * 1.2)).r;
		vec3 bark = mix(vec3(0.055, 0.040, 0.028), color.rgb * 0.20, smoothstep(0.35, 0.65, grain));
		ALBEDO = mix(bark, mix(color.rgb, vec3(0.85, 0.80, 0.62), 0.6), smoothstep(0.55, 1.0, up)) * mix(0.55, 1.15, facing);
		ALPHA = 1.0 - smoothstep(0.65, 1.0, age);
	}
}
