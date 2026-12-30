shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.50, 0.15);
uniform float strength = 0.22;
uniform vec2 half_size = vec2(11.0, 5.2);
uniform float source_width = 1.3;

varying vec3 place;
varying vec2 along;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	along = VERTEX.xz;
}

void fragment() {
	float reach = clamp((abs(along.y) - source_width) / (half_size.y - source_width), 0.0, 1.0);
	float ends = clamp((half_size.x - abs(along.x)) / 2.0, 0.0, 1.0);
	float flicker = 0.88 + 0.12 * sin(TIME * 1.7 + place.x * 0.5) * sin(TIME * 0.9 + place.z);
	ALBEDO = color;
	ALPHA = strength * pow(1.0 - reach, 2.4) * ends * flicker;
}
