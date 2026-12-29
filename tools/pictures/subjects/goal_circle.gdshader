shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.86);
const float FALLOFF = 0.0;
const float BRASS = 1.0;
const float SEAL = 2.0;
const float STEEL = 3.0;

vec3 to_ring(vec3 p) {
	return turn_x(p - vec3(0.0, -0.34, 0.0), -0.42);
}

vec2 map(vec3 p) {
	vec3 r = to_ring(p);
	float away = length(r.xz);
	float ring = max(abs(away - 0.68) - 0.095, abs(r.y) - 0.060);
	vec3 s = turn_y(r, floor(atan(r.x, r.z) / 0.5236 + 0.5) * -0.5236);
	ring = min(ring, block(s - vec3(0.0, 0.05, 0.68), vec3(0.036, 0.05, 0.11), 0.01));
	vec2 found = vec2(ring * 0.85, BRASS);
	found = nearer(found, vec2(max(away - 0.60, abs(r.y + 0.03) - 0.02), SEAL));
	float shaft = max(abs(p.x) - 0.125, max(p.y - 0.82, 0.22 - p.y));
	float point = max((abs(p.x) - (p.y + 0.24) * 0.76) * 0.78, p.y - 0.26);
	float arrow = min(shaft, point);
	return nearer(found, vec2(max(arrow, abs(p.z) - 0.10 + 0.05 * smoothstep(-0.10, 0.0, arrow)) * 0.8, STEEL));
}

float relief(vec3 p, float part) {
	return part == SEAL ? 0.0 : get_metal_relief(p) * 1.5;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == SEAL) {
		vec3 r = to_ring(p);
		Look look = matte(vec3(0.08, 0.045, 0.02), 0.7);
		look.glow = vec3(0.62, 0.30, 0.035) * (0.25 + 0.75 * smoothstep(0.10, 0.60, length(r.xz))) * mix(0.5, 1.3, cloud(r * 5.0));
		return look;
	}
	if (part == STEEL) {
		Look look = aged_metal(vec3(0.95, 0.93, 0.88), p, edge);
		look.color = max(look.color, vec3(0.50));
		look.metal = 0.7;
		look.glow = vec3(0.14, 0.13, 0.11);
		return look;
	}
	return aged_metal(vec3(0.92, 0.58, 0.18), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
