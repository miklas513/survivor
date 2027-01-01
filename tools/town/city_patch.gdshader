shader_type canvas_item;

uniform sampler2D built : filter_nearest;
uniform sampler2D empty : filter_nearest;
uniform vec2 pixel = vec2(0.001);

const int REACH = 3;

void fragment() {
	float change = 0.0;
	for (int y = -REACH; y <= REACH; y++) {
		for (int x = -REACH; x <= REACH; x++) {
			vec2 at = UV + vec2(float(x), float(y)) * pixel;
			vec3 gap = abs(texture(built, at).rgb - texture(empty, at).rgb);
			change += smoothstep(0.012, 0.05, max(gap.r, max(gap.g, gap.b)));
		}
	}
	COLOR = vec4(texture(built, UV).rgb, smoothstep(0.1, 0.75, change / 49.0));
}
