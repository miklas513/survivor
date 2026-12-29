shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(-0.02, 0.10, 0.74);
const float FALLOFF = 0.5;
const float FUR = 1.0;
const float NOSE = 2.0;
const float EYE = 3.0;
const float SCARF = 4.0;
const float LID = 6.0;

const vec3 SNOUT = vec3(0.0, -0.10, 0.95);
const vec3 CROWN = vec3(0.0, 0.75, 0.70);

vec3 to_head(vec3 p) {
	return turn_x(turn_y(p - vec3(0.06, 0.10, 0.0), 0.60), -0.03) / 0.92;
}

float get_combed(vec3 h, vec3 root, float fineness, float seed) {
	vec3 from_root = h - root;
	float away = length(from_root);
	vec3 way = from_root / away;
	return grain(vec3(way.xy * fineness, away * 3.6 + seed + way.z * 9.0));
}

float get_tufts(vec3 h, float fineness, float seed) {
	float throat = smoothstep(-0.20, -0.32, h.y + 0.25 * abs(h.x)) * smoothstep(-0.35, -0.10, h.z);
	float head = throat < 1.0 ? get_combed(h, SNOUT, fineness, seed) : 0.0;
	return throat > 0.0 ? mix(head, get_combed(h, CROWN, fineness, seed), throat) : head;
}

float get_skull(vec3 h) {
	vec3 q = vec3(abs(h.x), h.yz);
	float d = egg(h - vec3(0.0, 0.14, -0.08), vec3(0.34, 0.29, 0.38));
	d = blend(d, limb(h, vec3(0.0, 0.02, 0.18), vec3(0.0, -0.085, 0.76), 0.185, 0.095), 0.12);
	d = blend(d, limb(h, vec3(0.0, -0.14, 0.12), vec3(0.0, -0.205, 0.66), 0.13, 0.060), 0.05);
	d = blend(d, limb(q, vec3(0.05, -0.10, 0.70), vec3(0.13, -0.10, 0.36), 0.062, 0.09), 0.05);
	d = blend(d, egg(q - vec3(0.27, -0.06, -0.02), vec3(0.20, 0.27, 0.24)), 0.14);
	d = blend(d, limb(q, vec3(0.06, 0.20, 0.27), vec3(0.24, 0.24, 0.12), 0.045, 0.05), 0.07);
	d = carve(d, -egg(q - vec3(0.165, 0.105, 0.335), vec3(0.075, 0.042, 0.075)), 0.06);
	float mouth = max(abs(h.y + 0.168 + (h.z - 0.5) * 0.06 - q.x * 0.20) - 0.006, 0.26 - h.z);
	return carve(d, -mouth, 0.022);
}

float get_ear(vec3 h) {
	vec3 q = turn_z(vec3(abs(h.x), h.yz) - vec3(0.225, 0.33, -0.10), 0.20);
	q = turn_y(q, -0.45);
	float d = limb(q * vec3(1.0, 1.0, 1.5), vec3(0.0, 0.0, 0.0), vec3(0.0, 0.36, 0.0), 0.145, 0.012) * 0.7;
	float bowl = limb((q - vec3(0.0, 0.015, 0.075)) * vec3(1.0, 1.0, 1.3), vec3(0.0, 0.0, 0.0), vec3(0.0, 0.29, 0.0), 0.092, 0.004) * 0.75;
	return carve(d, -bowl, 0.02);
}

float get_ruff(vec3 h) {
	float d = egg(h - vec3(0.0, -0.42, -0.30), vec3(0.54, 0.62, 0.44));
	return blend(d, egg(h - vec3(0.0, -0.95, -0.20), vec3(0.78, 0.50, 0.50)), 0.2);
}

vec2 map(vec3 p) {
	vec3 h = to_head(p);
	vec3 q = vec3(abs(h.x), h.yz);
	float length_of_fur = mix(0.012, 0.085, smoothstep(0.75, -0.05, h.z));
	float d = blend(get_skull(h), get_ear(h) + 0.0, 0.05);
	float ruff = get_ruff(h);
	d = blend(d, ruff, 0.10);
	if (d < 0.12) {
		float tufts = get_tufts(h, 17.0, 0.0) * 0.5 + get_tufts(h, 44.0, 9.0) * 0.5;
		float ear_zone = smoothstep(0.36, 0.48, h.y);
		d += (tufts - 0.45) * length_of_fur * mix(1.0, 0.35, ear_zone);
	}
	vec2 found = vec2(d * 0.6, FUR);
	vec3 eye = turn_z(q - vec3(0.150, 0.105, 0.262), 0.35);
	found = nearer(found, vec2(egg(eye, vec3(0.066, 0.040, 0.060)), LID));
	found = nearer(found, vec2(egg(eye - vec3(-0.004, 0.0, 0.020), vec3(0.046, 0.026, 0.050)), EYE));
	float turn = atan(h.x, h.z + 0.28);
	float scarf = length(vec2(length((h.xz + vec2(0.0, 0.26)) * vec2(1.0, 1.05)) - 0.50, (h.y + 0.60 + 0.16 * cos(turn)) * 0.62)) - 0.105;
	scarf += 0.026 * sin((h.y + 0.16 * cos(turn)) * 46.0 + sin(turn * 3.0) * 2.4) + 0.012 * sin(turn * 11.0);
	found = nearer(found, vec2(scarf * 0.6, SCARF));
	float nose = egg(h - vec3(0.0, -0.055, 0.835), vec3(0.070, 0.052, 0.050));
	nose = blend(nose, egg(h - vec3(0.0, -0.10, 0.83), vec3(0.030, 0.045, 0.035)), 0.02);
	nose = carve(nose, -ball(q - vec3(0.042, -0.068, 0.880), 0.016), 0.012);
	found = nearer(found, vec2(nose, NOSE));
	found.x *= 0.92;
	return found;
}

float relief(vec3 p, float part) {
	if (part == FUR) {
		vec3 h = to_head(p);
		return (get_tufts(h, 95.0, 3.0) * 0.6 + get_tufts(h, 180.0, 5.0) * 0.4) * 0.012;
	}
	if (part == NOSE) {
		return grain(p * 90.0) * 0.004;
	}
	return part == SCARF ? get_cloth_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 h = to_head(p);
	vec3 q = vec3(abs(h.x), h.yz);
	if (part == NOSE) {
		return matte(vec3(0.018, 0.016, 0.017), 0.28);
	}
	if (part == SCARF) {
		return get_cloth(vec3(0.20, 0.018, 0.015), p, edge);
	}
	if (part == LID) {
		return matte(vec3(0.012, 0.010, 0.010), 0.4);
	}
	if (part == EYE) {
		vec2 at = q.xy - vec2(0.148, 0.105);
		float ring = length(at);
		vec3 amber = mix(vec3(0.85, 0.48, 0.06), vec3(0.30, 0.11, 0.01), smoothstep(0.012, 0.034, ring));
		Look look = matte(mix(vec3(0.004), amber, smoothstep(0.011, 0.015, ring)), 0.12);
		look.glow = look.color * 0.5 + vec3(0.8) * smoothstep(0.008, 0.004, length(at - vec2(-0.010, 0.012)));
		return look;
	}
	float strand = get_tufts(h, 80.0, 3.0) * 0.5 + get_tufts(h, 17.0, 0.0) * 0.5;
	float wobble = (cloud(h * 7.0) - 0.5) * 0.25;
	float pale = smoothstep(0.02, -0.12, h.y + wobble * 0.6 - smoothstep(0.1, 0.6, h.z) * 0.02);
	pale = max(pale, smoothstep(0.10, 0.03, length((q.xy - vec2(0.12, 0.215)) * vec2(0.8, 1.2)) + wobble * 0.2) * step(0.0, h.z) * 0.8);
	pale *= smoothstep(-1.0, -0.35, h.y + wobble) * 0.75 + 0.25;
	vec3 gray = mix(vec3(0.030, 0.031, 0.038), vec3(0.24, 0.235, 0.245), strand);
	vec3 white = mix(vec3(0.22, 0.195, 0.17), vec3(0.85, 0.79, 0.70), strand);
	vec3 color = mix(gray, white, pale);
	float stripe = smoothstep(0.12, 0.03, q.x + wobble * 0.3) * smoothstep(0.0, 0.1, h.y);
	color = mix(color, color * 0.45, stripe * 0.8);
	color = mix(color, vec3(0.02), smoothstep(0.03, 0.0, abs(h.y + 0.168 + (h.z - 0.5) * 0.06 - q.x * 0.20)) * step(0.25, h.z) * 0.8);
	Look look = matte(color, 0.7);
	look.fuzz = 0.8;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
