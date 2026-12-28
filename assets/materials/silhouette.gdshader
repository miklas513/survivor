shader_type canvas_item;

uniform vec4 silhouette_color : source_color = vec4(0.27, 0.25, 0.36, 1.0);

void fragment() {
	COLOR = vec4(silhouette_color.rgb, silhouette_color.a * texture(TEXTURE, UV).a);
}
