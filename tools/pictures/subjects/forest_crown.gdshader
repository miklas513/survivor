shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.02, 0.80);
const float FALLOFF = 0.0;
const float BARK = 1.0;
const float LEAF = 2.0;
const float GEM = 3.0;
const float THORN = 4.0;
const float RADIUS = 0.62;
const float SPIKES = 7.0;

vec3 to_crown(vec3 p) {
	return turn_x(p - vec3(0.0, -0.36, 0.0), -0.20);
}

vec2 get_spike(vec3 c, float index) {
	float turn = index / SPIKES * TAU;
	vec3 s = turn_y(c, -turn);
	s -= vec3(0.0, 0.03, RADIUS);
	float chance = hash11(index + 4.0);
	float front = cos(turn);
	float height = mix(0.60, 0.74, chance) + 0.30 * smoothstep(0.2, 1.0, front);
	float sway = (hash11(index + 17.0) - 0.5) * 0.30;
	vec2 stem = bow(s, vec3(0.0), vec3(-sway * 0.4, height * 0.5, 0.20), vec3(sway, height, 0.04));
	float d = stem.x - mix(0.150, 0.010, pow(stem.y, 0.9));
	float lean = chance > 0.5 ? 1.0 : -1.0;
	vec3 fork = vec3(-sway * 0.1, height * 0.36, 0.09);
	d = blend(d, limb(s, fork, fork + vec3(0.15 * lean, 0.16, 0.05), 0.042, 0.004), 0.03);
	fork = vec3(sway * 0.35, height * 0.60, 0.08);
	d = blend(d, limb(s, fork, fork + vec3(-0.11 * lean, 0.13, 0.04), 0.034, 0.004), 0.025);
	return vec2(d, stem.y > 0.62 ? THORN : BARK);
}

float get_leaf(vec3 c, vec3 place, float turn, float tilt, float size) {
	vec3 l = turn_x(turn_z(c - place, turn), tilt) / size;
	l.z += abs(l.x) * -0.45 + l.y * l.y * 0.25;
	float outline = length(vec2(abs(l.x) + 0.62, l.y)) - 1.15;
	return max(outline, abs(l.z) - 0.035) * size * 0.7;
}

vec2 map(vec3 p) {
	vec3 c = to_crown(p);
	float around = atan(c.x, c.z);
	vec2 cut = vec2(length(c.xz) - RADIUS, c.y);
	float d = 10.0;
	for (int strand = 0; strand < 4; strand++) {
		float phase = around * (strand < 2 ? 4.0 : -3.0) + float(strand) * 1.9;
		vec2 off = vec2(cos(phase), sin(phase)) * vec2(0.060, 0.090);
		d = blend(d, length(cut - off) - 0.058 - 0.012 * sin(around * 13.0 + float(strand) * 2.0), 0.018);
	}
	float band = length(max(abs(cut - vec2(0.0, 0.0)) - vec2(0.035, 0.115), 0.0)) - 0.03;
	d = blend(d, band, 0.03);
	float ropes = min(length(cut - vec2(0.045, 0.145)), length(cut - vec2(0.045, -0.145))) - 0.045 - 0.014 * sin(around * 46.0 + cut.x * 30.0);
	vec2 found = nearer(vec2(d, BARK), vec2(ropes, THORN));
	float cell = around / TAU * SPIKES;
	float near = floor(cell);
	vec2 spike = nearer(get_spike(c, near), get_spike(c, near + 1.0));
	spike = nearer(spike, nearer(get_spike(c, near - 1.0), get_spike(c, near + 2.0)));
	found = vec2(blend(found.x, spike.x, 0.05), spike.x < found.x ? spike.y : BARK);
	vec3 g = c - vec3(0.0, 0.10, RADIUS + 0.115);
	found = nearer(found, vec2(jewel(g, vec3(0.155, 0.21, 0.10)), GEM));
	vec3 q = vec3(abs(g.x), g.yz);
	vec2 claw = bow(q, vec3(0.10, -0.17, -0.05), vec3(0.19, 0.0, 0.03), vec3(0.055, 0.12, 0.06));
	found = nearer(found, vec2(claw.x - mix(0.036, 0.012, claw.y), BARK));
	claw = bow(q, vec3(0.02, -0.20, -0.02), vec3(0.05, -0.14, 0.09), vec3(0.03, -0.045, 0.085));
	found = nearer(found, vec2(claw.x - mix(0.030, 0.010, claw.y), BARK));
	found = nearer(found, vec2(get_leaf(c, vec3(-0.29, 0.03, 0.66), 1.25, -0.35, 0.17), LEAF));
	found = nearer(found, vec2(get_leaf(c, vec3(-0.40, -0.09, 0.57), 1.95, -0.30, 0.13), LEAF));
	found = nearer(found, vec2(get_leaf(c, vec3(0.31, 0.05, 0.64), -1.20, -0.35, 0.16), LEAF));
	found = nearer(found, vec2(get_leaf(c, vec3(0.27, -0.10, 0.67), -1.90, -0.30, 0.12), LEAF));
	found.x *= 0.72;
	return found;
}

float relief(vec3 p, float part) {
	if (part == GEM) {
		return 0.0;
	}
	vec3 c = to_crown(p);
	if (part == LEAF) {
		return grain(p * 24.0) * 0.012;
	}
	float around = atan(c.x, c.z);
	vec3 along = vec3(around * 3.0, length(c.xz) * 26.0, c.y * 9.0);
	return cloud(along) * 0.040 + grain(p * 60.0) * 0.004;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 c = to_crown(p);
	if (part == GEM) {
		return get_gem(vec3(0.95, 0.42, 0.04), p, n, 0.8);
	}
	if (part == LEAF) {
		Look look = matte(mix(vec3(0.10, 0.22, 0.045), vec3(0.30, 0.34, 0.07), cloud(p * 9.0)), 0.55);
		look.skin = 0.4;
		return look;
	}
	float ridge = cloud(vec3(c.x * 16.0, c.y * 5.0, c.z * 16.0));
	vec3 bark = mix(vec3(0.085, 0.052, 0.034), vec3(0.36, 0.245, 0.155), smoothstep(0.3, 0.68, ridge));
	float height = max(smoothstep(0.25, 0.75, c.y), part == THORN ? 0.8 : 0.0);
	bark = mix(bark, vec3(0.72, 0.58, 0.40) * mix(0.6, 1.2, ridge), height * 0.75);
	float moss = smoothstep(0.50, 0.62, cloud(p * 6.0 + 5.0) + n.y * 0.14) * smoothstep(0.4, 0.05, c.y);
	bark = mix(bark, vec3(0.13, 0.19, 0.045), moss * 0.8);
	return matte((bark + edge * vec3(0.10, 0.07, 0.045)) * mix(0.30, 1.0, smoothstep(-0.55, 0.25, c.z)), 0.68);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
