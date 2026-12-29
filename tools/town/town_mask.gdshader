shader_type canvas_item;

uniform sampler2D places : filter_nearest;
uniform int place = 1;
uniform vec2 pixel = vec2(0.001);

const int REACH = 7;

float is_place(vec2 at) {
	vec3 bits = step(0.5, texture(places, at).rgb);
	return float(int(bits.r + bits.g * 2.0 + bits.b * 4.0 + 0.5) == place);
}

void fragment() {
	float inside = 0.0;
	float total = 0.0;
	float glow = 0.0;
	for (int y = -REACH; y <= REACH; y++) {
		for (int x = -REACH; x <= REACH; x++) {
			float distance_squared = float(x * x + y * y);
			float hit = is_place(UV + vec2(float(x), float(y)) * pixel);
			float weight = exp(-distance_squared / 16.0);
			glow += hit * weight;
			total += weight;
			inside += hit * step(distance_squared, 2.5) / 9.0;
		}
	}
	COLOR = vec4(inside, glow / total, 0.0, 1.0);
}
