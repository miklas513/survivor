shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform sampler2D sheet : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D second : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float sheet_size = 14.0;
uniform float patch_size = 84.0;
uniform float second_from = 0.945;
uniform bool as_paths = true;
uniform vec3 light_tint : source_color = vec3(1.0);
uniform vec3 dark_tint : source_color = vec3(0.91, 0.95, 0.95);

varying vec3 place;

float get_step(float value, float from) {
	float blur = max(fwidth(value), 0.0005);
	return smoothstep(from - blur, from + blur, value);
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 spot = place.xz;
	float wobble = (texture(noise, spot / 11.0).r - 0.5) * 0.035;
	float patches = texture(noise, spot / patch_size).r + wobble;
	if (as_paths) {
		patches = 1.0 - abs(patches - 0.5) * 2.0;
	}
	float shapes = texture(noise, spot.yx / (patch_size * 0.72) + 0.37).r + wobble;
	vec3 color = texture(sheet, spot / sheet_size).rgb;
	color *= mix(light_tint, dark_tint, get_step(shapes, 0.54));
	float covered = get_step(patches, second_from);
	color = mix(color, texture(second, spot.yx / sheet_size + 0.21).rgb, covered);
	ALBEDO = color;
}
