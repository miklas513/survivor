shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.85);
const float FALLOFF = 0.0;
const float WOOD = 1.0;
const float SACK = 2.0;
const float IRON = 3.0;
const float FRAME_WOOD = 4.0;

vec3 to_store(vec3 p) {
	return turn_y(turn_x(p, -0.34), 0.60);
}

vec2 map(vec3 p) {
	vec3 s = to_store(p);
	vec3 c = s - vec3(-0.20, -0.14, -0.06);
	vec2 found = vec2(block(c, vec3(0.46, 0.46, 0.46), 0.01), WOOD);
	vec3 a = abs(c);
	float bars = block(vec3(a.x - 0.44, a.y - 0.44, c.z), vec3(0.075, 0.075, 0.52), 0.01);
	bars = min(bars, block(vec3(a.x - 0.44, c.y, a.z - 0.44), vec3(0.075, 0.52, 0.075), 0.01));
	bars = min(bars, block(vec3(c.x, a.y - 0.44, a.z - 0.44), vec3(0.52, 0.075, 0.075), 0.01));
	found = nearer(found, vec2(bars, FRAME_WOOD));
	vec3 corner = a - vec3(0.47);
	found = nearer(found, vec2(block(corner, vec3(0.075), 0.01), IRON));
	vec3 k = s - vec3(0.55, -0.30, 0.34);
	float sack = egg(k, vec3(0.31, 0.37, 0.29)) + 0.03 * sin(atan(k.z, k.x) * 7.0) * smoothstep(0.0, 0.4, k.y);
	sack = blend(sack, egg(k - vec3(0.0, 0.43, 0.0), vec3(0.15, 0.09, 0.15)), 0.07);
	return nearer(found, vec2(sack * 0.7, SACK));
}

float relief(vec3 p, float part) {
	vec3 s = to_store(p);
	if (part == SACK) {
		return 0.004 * (sin(s.x * 90.0) + sin(s.y * 90.0)) + cloud(s * 6.0) * 0.03;
	}
	return part == IRON ? get_metal_relief(p) : grain(s * vec3(6.0, 30.0, 6.0)) * 0.012;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_store(p);
	if (part == SACK) {
		return matte(vec3(0.66, 0.52, 0.32) * mix(0.7, 1.15, cloud(s * 7.0)), 0.95);
	}
	if (part == IRON) {
		return aged_metal(vec3(0.46, 0.44, 0.43), p, edge);
	}
	float gap = smoothstep(0.06, 0.0, abs(fract((s.y + 0.14) * 5.4) - 0.5) - 0.44);
	vec3 wood = vec3(0.50, 0.28, 0.12) * mix(0.55, 1.2, grain(s * vec3(6.0, 30.0, 6.0)));
	wood *= part == FRAME_WOOD ? 0.72 : mix(0.3, 1.0, gap);
	return matte(wood + edge * 0.10, 0.85);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
