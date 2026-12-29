shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.94);
const float FALLOFF = 0.0;
const float IRON = 1.0;
const float BOLT = 2.0;

float get_segment(vec3 p, vec2 a, vec2 b, float wide_a, float wide_b) {
	vec2 pa = p.xy - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h) + abs(p.z) * 0.8 - mix(wide_a, wide_b, h);
}

float get_bolt(vec3 p) {
	p.z -= 0.20;
	float d = get_segment(p, vec2(0.36, 0.92), vec2(-0.12, 0.26), 0.055, 0.150);
	d = min(d, get_segment(p, vec2(-0.12, 0.26), vec2(0.20, 0.12), 0.150, 0.125));
	d = min(d, get_segment(p, vec2(0.20, 0.12), vec2(-0.20, -0.36), 0.125, 0.095));
	d = min(d, get_segment(p, vec2(-0.20, -0.36), vec2(0.03, -0.42), 0.095, 0.075));
	d = min(d, get_segment(p, vec2(0.03, -0.42), vec2(-0.32, -0.94), 0.075, 0.004));
	d = min(d, get_segment(p, vec2(-0.14, 0.24), vec2(-0.48, 0.12), 0.070, 0.045));
	d = min(d, get_segment(p, vec2(-0.48, 0.12), vec2(-0.56, -0.12), 0.045, 0.036));
	d = min(d, get_segment(p, vec2(-0.56, -0.12), vec2(-0.86, -0.30), 0.036, 0.003));
	d = min(d, get_segment(p, vec2(0.20, 0.10), vec2(0.50, 0.00), 0.065, 0.045));
	d = min(d, get_segment(p, vec2(0.50, 0.00), vec2(0.50, -0.22), 0.045, 0.036));
	return min(d, get_segment(p, vec2(0.50, -0.22), vec2(0.84, -0.46), 0.036, 0.003)) * 0.72;
}

float get_link(vec3 l, float angle) {
	l = turn_y(l, angle);
	l.y -= clamp(l.y, -0.115, 0.115);
	return length(vec2(length(l.xy) - 0.150, l.z)) - 0.056;
}

float get_chain(vec3 p) {
	vec3 c = turn_z(p - vec3(0.0, 0.02, -0.06), 0.95);
	float d = get_link(c, 0.35);
	d = min(d, get_link(c - vec3(0.0, 0.40, 0.0), 1.45));
	d = min(d, get_link(c + vec3(0.0, 0.40, 0.0), 1.45));
	d = min(d, get_link(c - vec3(0.0, 0.78, 0.0), 0.35));
	return min(d, get_link(c + vec3(0.0, 0.78, 0.0), 0.35));
}

vec2 map(vec3 p) {
	return nearer(vec2(get_chain(p), IRON), vec2(get_bolt(p), BOLT));
}

float relief(vec3 p, float part) {
	return part == BOLT ? 0.0 : get_metal_relief(p) * 1.5;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BOLT) {
		float heart = smoothstep(0.0, -0.075, get_bolt(vec3(p.xy, 0.20)));
		Look look = matte(vec3(0.0), 1.0);
		look.glow = mix(vec3(0.03, 0.22, 0.95), vec3(0.50, 1.15, 2.1), heart) + vec3(1.6, 1.5, 1.2) * smoothstep(0.62, 1.0, heart);
		return look;
	}
	Look look = aged_metal(vec3(0.38, 0.38, 0.42), p, edge);
	float near = exp(-max(get_bolt(p), 0.0) * 6.0);
	look.glow = look.color * vec3(0.25, 0.75, 2.2) * near * 1.6;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
