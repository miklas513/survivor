shader_type spatial;

uniform bool animated = true;
uniform float flash_glow = 0.35;
uniform float eye_glow = 2.5;
uniform float bob_height = 0.05;

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float flash = 0.0;
instance uniform float walk_phase = 0.0;

varying float glow;

vec3 srgb_to_linear(vec3 color) {
	return pow(color, vec3(2.2));
}

void swing_limbs(inout vec3 vertex, inout vec3 normal, vec2 bob, vec2 limb, float phase) {
	float swing = limb.x * sin(phase);
	float pivot_height = limb.y;
	mat2 limb_rotation = mat2(vec2(cos(swing), sin(swing)), vec2(-sin(swing), cos(swing)));
	vec2 from_pivot = vec2(vertex.y - pivot_height, vertex.z);
	vec2 swung = limb_rotation * from_pivot;
	vertex.y = swung.x + pivot_height + bob.x * bob_height * abs(cos(phase));
	vertex.z = swung.y;
	normal.yz = limb_rotation * normal.yz;
}

void vertex() {
	if (animated) {
		swing_limbs(VERTEX, NORMAL, UV, UV2, walk_phase);
	}
	glow = 1.0 - COLOR.a;
}

void fragment() {
	vec3 color = srgb_to_linear(COLOR.rgb) * tint.rgb;
	ALBEDO = mix(color, vec3(1.0), flash);
	EMISSION = color * glow * eye_glow + vec3(flash * flash_glow);
	ROUGHNESS = 0.9;
}
