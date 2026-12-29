shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../sword.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.93);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float BRASS = 2.0;
const float GRIP = 3.0;
const float SLASH = 4.0;

vec3 to_sword(vec3 p) {
	return turn_y(turn_z(p - vec3(-0.30, -0.44, 0.10), 0.82), 0.16);
}

vec3 to_slash(vec3 p) {
	vec3 c = p - vec3(0.10, -0.16, -0.16);
	return vec3(length(c.xy * vec2(1.0, 0.96)), atan(c.y, -c.x), c.z);
}

float get_slash(vec3 p) {
	vec3 s = to_slash(p);
	float along = clamp((s.y + 0.55) / 2.85, 0.0, 1.0);
	float width = 0.34 * pow(sin(along * 3.14159), 0.75) * mix(0.55, 1.0, along);
	float ragged = 0.035 * cloud(vec3(s.y * 3.0, s.x * 16.0, 2.0));
	float sheet = max(s.x - 0.90, 0.90 - width + ragged - s.x);
	return max(sheet, abs(s.z) - 0.05 * smoothstep(0.93, 0.80, s.x) - 0.006) * 0.7;
}

vec2 map(vec3 p) {
	vec3 s = to_sword(p);
	vec2 found = vec2(get_blade(s, 1.34, 0.175, 9.0), STEEL);
	found = nearer(found, vec2(get_guard(s, 0.32, 0.07), BRASS));
	found = nearer(found, vec2(get_grip(s, 0.38), GRIP));
	found = nearer(found, vec2(egg(s - vec3(0.0, -0.45, 0.0), vec3(0.090, 0.078, 0.070)), BRASS));
	return nearer(found, vec2(get_slash(p), SLASH));
}

float relief(vec3 p, float part) {
	if (part == SLASH) {
		vec3 s = to_slash(p);
		return cloud(vec3(s.y * 2.5, s.x * 24.0, 0.0)) * 0.03;
	}
	return part == GRIP ? get_leather_relief(p) : get_metal_relief(p) * 0.8;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == SLASH) {
		vec3 s = to_slash(p);
		float streak = cloud(vec3(s.y * 2.2, s.x * 26.0, 0.0));
		float bright = smoothstep(0.55, 0.90, s.x);
		Look look = matte(vec3(0.12, 0.24, 0.36), 0.3);
		look.glow = mix(vec3(0.02, 0.07, 0.15), vec3(0.42, 0.80, 1.15), bright * bright) * mix(0.35, 1.25, streak);
		look.glow += vec3(0.9, 1.0, 1.0) * smoothstep(0.855, 0.895, s.x) * 0.8;
		return look;
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.20, 0.090, 0.042), p, edge);
	}
	return aged_metal(part == BRASS ? vec3(0.62, 0.40, 0.16) : vec3(0.72, 0.74, 0.78), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
