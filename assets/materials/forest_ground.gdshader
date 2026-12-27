shader_type spatial;

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 moss_color : source_color = vec3(0.145, 0.265, 0.205);
uniform vec3 grass_color : source_color = vec3(0.17, 0.305, 0.215);
uniform vec3 meadow_color : source_color = vec3(0.2, 0.345, 0.225);
uniform vec3 soil_color : source_color = vec3(0.245, 0.235, 0.19);
uniform float soil_glow = 0.0;
uniform float patch_size = 40.0;
uniform float detail_size = 9.0;
uniform float edge_softness = 0.02;

varying vec2 ground_position;

float layer(float value, float threshold) {
	return smoothstep(threshold - edge_softness, threshold + edge_softness, value);
}

void vertex() {
	ground_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float patches = texture(noise, ground_position / patch_size).r;
	float detail = texture(noise, ground_position / detail_size).r;
	float grass_height = mix(patches, detail, 0.25);
	float soil_height = mix(texture(noise, ground_position.yx / patch_size + 0.37).r, detail, 0.2);

	vec3 color = mix(moss_color, grass_color, layer(grass_height, 0.44));
	color = mix(color, meadow_color, layer(grass_height, 0.6));
	float soil = layer(soil_height, 0.7);
	color = mix(color, soil_color, soil);
	ALBEDO = color;
	EMISSION = soil_color * soil * soil_glow;
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
}
