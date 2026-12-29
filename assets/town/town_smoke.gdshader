shader_type canvas_item;

uniform vec3 smoke_color : source_color = vec3(0.32, 0.35, 0.39);
uniform float density = 0.6;

varying float seed;

void vertex() {
	seed = COLOR.r;
}

void fragment() {
	float rise = 1.0 - UV.y;
	float wander = texture(TEXTURE, vec2(seed + rise * 0.3 - TIME * 0.03, seed * 7.0)).r - 0.5;
	float middle = 0.24 + pow(rise, 1.6) * 0.42 + wander * rise * 0.5;
	float width = 0.045 + rise * 0.2;
	float body = 1.0 - smoothstep(0.0, 1.0, abs(UV.x - middle) / width);
	float curls = texture(TEXTURE, vec2(UV.x * 0.55 + seed * 3.0, UV.y * 0.8 + TIME * 0.09)).r;
	float fade = smoothstep(0.0, 0.05, rise) * (1.0 - smoothstep(0.35, 0.95, rise));
	COLOR = vec4(smoke_color, body * smoothstep(0.25, 0.75, curls) * fade * density);
}
