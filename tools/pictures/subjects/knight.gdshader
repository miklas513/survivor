shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.02, 0.13, 0.74);
const float FALLOFF = 0.55;
const float STEEL = 1.0;
const float BRASS = 2.0;
const float PLUME = 3.0;
const float CLOTH = 4.0;
const float DARK = 5.0;

vec3 to_helm(vec3 p) {
	return turn_x(turn_y(p - vec3(0.0, 0.13, 0.10), 0.50), -0.06);
}

vec3 to_body(vec3 p) {
	return turn_y(p - vec3(0.0, -0.50, -0.05), 0.22);
}

float get_helm_wall(vec3 q) {
	float front = smoothstep(-0.12, 0.22, q.z);
	float keel = 0.17 * front;
	float dome = clamp((q.y - 0.05) / 0.40, 0.0, 1.0);
	float radius = 0.335 * sqrt(max(1.0 - pow(dome, 2.5), 0.0001));
	radius -= 0.035 * smoothstep(0.0, -0.42, q.y);
	float ring = length(vec2(abs(q.x) + keel, q.z * 0.90)) - radius - keel * 0.72;
	return max(ring, q.y - 0.45) * 0.72;
}

vec2 get_helm(vec3 q) {
	float wall = get_helm_wall(q);
	float front = smoothstep(0.02, 0.06, q.z);
	float mask = front * step(q.y, 0.115);
	float d = wall - 0.018 * mask * smoothstep(-0.44, -0.40, q.y);
	float brow = smoothstep(0.012, 0.0, abs(q.y - 0.142) - 0.034);
	float spine = smoothstep(0.012, 0.0, abs(q.x) - 0.030) * step(0.0, q.z);
	float comb = smoothstep(0.010, 0.0, abs(q.x) - 0.022) * smoothstep(0.2, 0.3, q.y);
	float trim = max(max(brow, spine * step(q.y, 0.17)), smoothstep(0.01, 0.0, abs(q.y + 0.385) - 0.028));
	d -= 0.020 * trim + 0.022 * comb;
	float part = max(trim, comb) > 0.5 ? BRASS : STEEL;
	float slit = max(abs(q.y - 0.052 - abs(q.x) * 0.10) - 0.033, max(0.036 - abs(q.x), abs(q.x) - 0.30));
	d = carve(d, -max(slit, 0.04 - q.z), 0.01);
	vec3 h = q;
	h.x = abs(h.x) - 0.075;
	float column = clamp(round(h.x / 0.052), 0.0, 3.0);
	h.x -= column * 0.052;
	h.y += 0.09 + column * 0.012;
	h.y -= clamp(round(h.y / 0.085), -2.0, 0.0) * 0.085;
	float hole = length(vec2(h.x, max(abs(h.y) - 0.020, 0.0))) - 0.0115;
	d = carve(d, -max(hole, -q.z), 0.006);
	d = max(d, -(wall + 0.045));
	d = max(d, -0.42 - q.y);
	vec2 found = vec2(d, part);
	vec3 bolt = vec3(abs(q.x) - 0.305, q.y - 0.10, q.z - 0.02);
	found = nearer(found, vec2(egg(bolt, vec3(0.055, 0.06, 0.06)), BRASS));
	found = nearer(found, vec2(egg(q - vec3(0.0, -0.05, 0.0), vec3(0.22, 0.34, 0.26)), DARK));
	return found;
}

float get_plume(vec3 q) {
	vec2 arc = bow(q, vec3(0.0, 0.42, 0.06), vec3(0.02, 0.92, -0.18), vec3(0.06, 0.18, -0.74));
	float width = mix(0.055, 0.15, smoothstep(0.0, 0.45, arc.y)) * mix(1.0, 0.35, smoothstep(0.55, 1.0, arc.y));
	float strands = grain(vec3(q.x * 40.0 + arc.y * 4.0, arc.x * 34.0, arc.y * 6.0));
	return (arc.x - width + strands * 0.055) * 0.5;
}

vec2 get_pauldron(vec3 b, float side) {
	vec3 q = b - vec3(0.60 * side, -0.02, 0.02);
	q.x *= side;
	float angle = atan(q.y + 0.42, q.x + 0.62);
	float lame = fract(-angle * 5.4 + 0.1);
	float shell = egg(q, vec3(0.30, 0.27, 0.32));
	float lip = smoothstep(0.80, 0.86, lame);
	shell += 0.040 * lame - 0.012 * lip;
	shell = max(shell * 0.7, -(shell + 0.05));
	vec2 found = vec2(shell, lip > 0.5 ? BRASS : STEEL);
	vec3 arm = q - vec3(0.13, -0.42, 0.0);
	float band = fract(arm.y * 6.0);
	float sleeve = length(arm.xz * vec2(1.0, 0.9)) - 0.175 + band * 0.025;
	found = nearer(found, vec2(max(sleeve * 0.7, arm.y - 0.3), STEEL));
	return found;
}

vec2 get_body(vec3 b) {
	vec3 neck = b - vec3(0.0, 0.31, 0.02);
	float lame = fract(neck.y * 8.0);
	float gorget = length(neck.xz * vec2(1.0, 0.95)) - 0.245 + neck.y * 0.42 + lame * 0.022;
	gorget = max(gorget * 0.7, abs(neck.y + 0.06) - 0.19);
	vec2 found = vec2(gorget, lame > 0.84 ? BRASS : STEEL);
	float chest = egg(b - vec3(0.0, -0.42, 0.0), vec3(0.62, 0.62, 0.36));
	float folds = sin(b.x * 19.0 + sin(b.y * 6.0) * 1.8 + b.y * 3.0) * smoothstep(0.25, -0.2, b.y) * 0.055;
	found = nearer(found, vec2((chest - 0.018 + folds) * 0.6, CLOTH));
	float cape = egg(b - vec3(0.0, -0.40, -0.26), vec3(0.86, 0.62, 0.24));
	cape += sin(b.x * 16.0 + b.y * 2.0) * 0.022;
	return nearer(found, vec2(cape * 0.7, CLOTH));
}

vec2 map(vec3 p) {
	vec3 q = to_helm(p);
	vec3 b = to_body(p);
	vec2 found = get_helm(q);
	found = nearer(found, vec2(get_plume(q), PLUME));
	found = nearer(found, get_body(b));
	found = nearer(found, get_pauldron(b, 1.0));
	return nearer(found, get_pauldron(b, -1.0));
}

float relief(vec3 p, float part) {
	if (part == STEEL || part == BRASS) {
		return cloud(p * 6.0) * 0.007 + grain(p * vec3(90.0, 14.0, 90.0)) * 0.0006;
	}
	if (part == PLUME) {
		vec3 q = to_helm(p);
		vec2 arc = bow(q, vec3(0.0, 0.42, 0.06), vec3(0.02, 0.92, -0.18), vec3(0.06, 0.18, -0.74));
		return grain(vec3(q.x * 110.0 + arc.y * 9.0, arc.x * 90.0, arc.y * 9.0)) * 0.014;
	}
	return get_cloth_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == STEEL) {
		return aged_metal(vec3(0.54, 0.56, 0.60), p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.60, 0.37, 0.14), p, edge);
	}
	if (part == DARK) {
		return matte(vec3(0.006), 1.0);
	}
	if (part == PLUME) {
		vec3 q = to_helm(p);
		float strand = grain(vec3(q.x * 50.0, q.y * 14.0, q.z * 14.0));
		Look look = matte(mix(vec3(0.09, 0.004, 0.004), vec3(0.50, 0.032, 0.022), strand), 0.6);
		look.fuzz = 0.7;
		return look;
	}
	return get_cloth(vec3(0.22, 0.019, 0.016), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
