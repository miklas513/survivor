shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

#include "drawn.gdshaderinc"

uniform int frames = 1;
uniform float speed = 0.0;
uniform float lift = 0.03;

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float progress = -1.0;

void vertex() {
	VERTEX += vec3(UV2.x, lift, -UV2.y);
	float share = progress >= 0.0 ? min(progress, 0.999) : fract(TIME * speed / float(frames));
	UV = get_cell_uv(UV, int(share * float(frames)));
}

void fragment() {
	vec4 look = texture(picture, UV);
	ALBEDO = look.rgb * tint.rgb;
	ALPHA = look.a * tint.a;
}
