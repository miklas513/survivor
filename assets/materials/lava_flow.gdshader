shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform sampler2D sheet : source_color, repeat_enable, filter_linear_mipmap;
uniform float sheet_size = 4.4;
uniform float flow_speed = 0.30;

const float LAVA_HALF_WIDTH = 1.24;
const float UNDER_BANK = 0.12;

varying vec2 along;

void vertex() {
	along = VERTEX.xz;
}

void fragment() {
	if (abs(along.y) > LAVA_HALF_WIDTH + UNDER_BANK) {
		discard;
	}
	vec2 start = MODEL_MATRIX[3].xz * 0.37;
	ALBEDO = texture(sheet, (along + start - vec2(TIME * flow_speed, 0.0)) / sheet_size).rgb;
}
