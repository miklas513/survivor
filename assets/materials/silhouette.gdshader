shader_type canvas_item;

uniform vec4 silhouette_color : source_color = vec4(0.36, 0.31, 0.25, 1.0);

void fragment() {
	COLOR = vec4(silhouette_color.rgb, silhouette_color.a * texture(TEXTURE, UV).a);
}
