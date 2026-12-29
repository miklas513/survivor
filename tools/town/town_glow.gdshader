shader_type spatial;
render_mode cull_disabled;

#include "town_noise.gdshaderinc"

uniform int bake_pass = 0;
uniform bool leaded = true;
uniform float flicker_level = 1.0;

varying vec3 local;
varying vec3 size;
varying flat vec4 info;

void vertex() {
	size = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	local = VERTEX;
	info = INSTANCE_CUSTOM;
}

void fragment() {
	vec2 metres = local.xy * size.xy;
	float strength = info.z * 8.0;
	vec3 color = COLOR.rgb;
	float shade = 1.0;
	if (leaded) {
		vec2 lattice = vec2(metres.x + metres.y * 0.72, metres.x - metres.y * 0.72) * 5.2;
		vec2 cell = floor(lattice);
		vec2 border = abs(fract(lattice) - 0.5);
		float lead = smoothstep(0.42, 0.47, max(border.x, border.y));
		float pane = hash31(vec3(cell, info.y * 91.0));
		float lamp = 1.0 - smoothstep(0.0, 0.75, length(local.xy - vec2(info.y - 0.5, -0.1)));
		float curtain = smoothstep(0.24, 0.5, abs(local.x)) * 0.55;
		shade = (0.32 + 0.45 * pane + lamp * 1.1) * (1.0 - lead * 0.93) * (1.0 - curtain);
		shade *= 0.55 + 0.7 * fbm(vec3(metres * 2.4, info.y * 30.0));
		color = mix(color * vec3(1.0, 0.66, 0.42), color, clamp(lamp + pane * 0.4, 0.0, 1.0));
	} else {
		shade = 0.75 + 0.5 * fbm(vec3(metres * 6.0, info.y * 30.0));
	}
	ALBEDO = color * 0.03 + vec3(0.006, 0.009, 0.014);
	ROUGHNESS = 0.18;
	EMISSION = color * shade * strength * mix(1.0, flicker_level, step(0.001, strength));
	if (bake_pass > 0) {
		int place = int(info.x * 8.0 + 0.5);
		vec3 place_bits = vec3(float(place & 1), float((place >> 1) & 1), float((place >> 2) & 1));
		ALBEDO = vec3(0.0);
		SPECULAR = 0.0;
		ROUGHNESS = 1.0;
		EMISSION = bake_pass == 1 ? place_bits : vec3(clamp(-VERTEX.z / 160.0, 0.0, 1.0), 0.0, 0.0);
	}
}
