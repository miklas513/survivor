shader_type spatial;
stencil_mode write, compare_always, 0;

#include "hit_flash.gdshaderinc"

uniform float flash_glow = 0.28;
uniform float eye_glow = 2.5;
uniform float bob_height = 0.05;
uniform float flaps_per_stride = 2.0;

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float flash = 0.0;
instance uniform float walk_phase = 0.0;

varying float glow;

vec3 srgb_to_linear(vec3 color) {
	return pow(color, vec3(2.2));
}

mat2 rotation(float angle) {
	return mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
}

void vertex() {
	float swing_amplitude = UV2.x;
	float pivot_height = UV2.y;
	float bob_strength = UV.x;
	float flap_amplitude = UV.y;

	mat2 swing = rotation(swing_amplitude * sin(walk_phase));
	mat2 flap = rotation(sign(VERTEX.x) * flap_amplitude * sin(walk_phase * flaps_per_stride));

	VERTEX.y -= pivot_height;
	VERTEX.yz = swing * VERTEX.yz;
	VERTEX.xy = flap * VERTEX.xy;
	VERTEX.y += pivot_height + bob_strength * bob_height * abs(cos(walk_phase));
	NORMAL.yz = swing * NORMAL.yz;
	NORMAL.xy = flap * NORMAL.xy;
	glow = 1.0 - COLOR.a;
}

void fragment() {
	vec3 color = srgb_to_linear(COLOR.rgb) * tint.rgb;
	ALBEDO = cover_with_flash(color, flash);
	EMISSION = color * glow * eye_glow + FLASH_COLOR * flash * flash_glow;
	ROUGHNESS = 0.9;
}
