shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../sword.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float STEEL = 1.0;
const float GOLD = 2.0;
const float GRIP = 3.0;
const float HALO = 4.0;
const float RUBY = 5.0;
const float SLASH = 6.0;

vec3 to_sword(vec3 p) {
	return turn_y(turn_z(p - vec3(-0.40, -0.40, 0.20), 0.7854), 0.14);
}

vec3 to_ring(vec3 p) {
	return vec3(length(p.xy), atan(p.y, p.x), p.z + 0.12);
}

float get_ring(vec3 p) {
	vec3 r = to_ring(p);
	float along = fract((r.y + 0.9) / 3.14159);
	float width = 0.30 * pow(along, 0.8) * smoothstep(1.0, 0.93, along);
	float sheet = max(r.x - 0.66, 0.66 - width + 0.03 * cloud(vec3(r.y * 3.0, r.x * 16.0, 1.0)) - r.x);
	return max(sheet, abs(r.z) - 0.035) * 0.6;
}

vec2 map(vec3 p) {
	vec3 s = to_sword(p);
	vec2 found = vec2(get_blade(s, 1.52, 0.265, 7.0), STEEL);
	vec3 q = mirror(s);
	float guard = get_guard(s, 0.42, -0.10);
	vec2 horn = bow(q, vec3(0.36, -0.08, 0.0), vec3(0.50, -0.02, 0.0), vec3(0.46, 0.20, 0.0));
	guard = min(guard, horn.x - mix(0.062, 0.006, horn.y));
	found = nearer(found, vec2(guard, GOLD));
	found = nearer(found, vec2(jewel(s - vec3(0.0, 0.01, 0.085), vec3(0.105, 0.125, 0.07)), RUBY));
	found = nearer(found, vec2(get_grip(s, 0.42), GRIP));
	found = nearer(found, vec2(egg(s - vec3(0.0, -0.50, 0.0), vec3(0.105, 0.090, 0.080)), GOLD));
	found = nearer(found, vec2(get_ring(p), SLASH));
	return nearer(found, vec2(get_halo(p + vec3(0.0, 0.0, 0.24), 0.70), HALO));
}

float relief(vec3 p, float part) {
	if (part == SLASH) {
		vec3 r = to_ring(p);
		return cloud(vec3(r.y * 2.5, r.x * 24.0, 0.0)) * 0.03;
	}
	if (part == RUBY) {
		return 0.0;
	}
	return part == GRIP ? get_leather_relief(p) : get_metal_relief(p) * 0.8;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == SLASH) {
		vec3 r = to_ring(p);
		float streak = cloud(vec3(r.y * 2.2, r.x * 26.0, 0.0));
		float bright = smoothstep(0.36, 0.66, r.x);
		Look look = matte(vec3(0.20, 0.08, 0.02), 0.4);
		look.glow = mix(vec3(0.20, 0.022, 0.002), vec3(0.80, 0.15, 0.008), bright * bright) * mix(0.35, 1.35, streak) + vec3(1.1, 0.45, 0.07) * smoothstep(0.615, 0.655, r.x);
		return look;
	}
	if (part == RUBY) {
		return get_gem(vec3(0.90, 0.015, 0.03), p, n, 1.1);
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.16, 0.035, 0.028), p, edge);
	}
	if (part == STEEL) {
		vec3 s = to_sword(p);
		Look look = aged_metal(vec3(0.78, 0.74, 0.68), p, edge);
		float rune = smoothstep(0.014, 0.006, abs(s.x)) + smoothstep(0.010, 0.004, abs(fract(s.y * 6.0) - 0.5) * 0.16 + max(abs(s.x) - 0.035, 0.0));
		look.glow = vec3(1.9, 0.72, 0.10) * clamp(rune, 0.0, 1.0) * smoothstep(0.10, 0.16, s.y) * smoothstep(1.10, 0.95, s.y);
		return look;
	}
	Look look = aged_metal(part == HALO ? vec3(0.62, 0.37, 0.11) : vec3(0.84, 0.54, 0.17), p, edge);
	if (part == HALO) {
		look.glow = vec3(0.34, 0.10, 0.01) * edge;
	}
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
