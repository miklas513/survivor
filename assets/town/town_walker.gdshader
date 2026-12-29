shader_type canvas_item;

uniform sampler2D depth_picture : filter_nearest;
uniform vec2 picture_size = vec2(1760.0, 960.0);
uniform vec3 night_tint : source_color = vec3(1.0, 1.0, 1.0);

varying vec2 on_picture;
varying float own_depth;

void vertex() {
	on_picture = VERTEX / picture_size;
	own_depth = COLOR.r;
}

void fragment() {
	vec4 figure = texture(TEXTURE, UV);
	float scene_depth = texture(depth_picture, on_picture).r;
	COLOR = vec4(figure.rgb * night_tint, figure.a * step(own_depth, scene_depth + 0.004));
}
