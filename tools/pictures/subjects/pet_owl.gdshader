shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.06, 0.78);
const float FALLOFF = 0.45;
const float FEATHER = 1.0;
const float DISC = 2.0;
const float EYE = 3.0;
const float BEAK = 4.0;
const float LID = 5.0;

vec3 to_owl(vec3 p) {
	return turn_x(turn_y(p - vec3(0.0, 0.14, 0.0), 0.34), -0.06);
}

float get_plume(vec3 o, float fineness, float seed) {
	return get_comb(o - vec3(0.0, 0.75, 0.05), fineness, seed);
}

vec2 map(vec3 p) {
	vec3 o = to_owl(p);
	vec3 q = mirror(o);
	float body = egg(o - vec3(0.0, -0.78, -0.10), vec3(0.58, 0.66, 0.46));
	float head = egg(o - vec3(0.0, 0.05, -0.02), vec3(0.52, 0.45, 0.45));
	float d = blend(body, head, 0.14);
	vec2 tuft = bow(q, vec3(0.17, 0.30, 0.22), vec3(0.34, 0.42, 0.16), vec3(0.46, 0.68, 0.02));
	d = blend(d, tuft.x - mix(0.125, 0.006, tuft.y), 0.07);
	if (d < 0.1) {
		float ruffle = get_comb(o - vec3(0.0, 0.0, 0.6), 24.0, 0.0);
		d += mix((get_plume(o, 15.0, 0.0) * 0.6 + get_plume(o, 36.0, 3.0) * 0.4 - 0.5) * 0.09, (ruffle - 0.5) * 0.05, smoothstep(-0.42, -0.30, o.y));
	}
	vec2 found = vec2(d * 0.6, FEATHER);
	vec3 r = turn_y(q - vec3(0.205, 0.035, 0.34), 0.42);
	float reach = length(r.xy * vec2(1.0, 0.92));
	float dish = max(abs(r.z - 0.055 + 0.16 * reach) - 0.030 - 0.02 * smoothstep(0.16, 0.24, reach), reach - 0.255);
	dish += (get_comb(r + vec3(0.0, 0.0, 0.12), 20.0, 2.0) - 0.5) * 0.022;
	found = nearer(found, vec2(dish * 0.6, DISC));
	float ridge = bow(q, vec3(0.025, 0.02, 0.50), vec3(0.15, 0.13, 0.53), vec3(0.42, 0.31, 0.26)).x - 0.046;
	ridge += (get_strands(o.yxz, 40.0, 2.0) - 0.5) * 0.03;
	found = nearer(found, vec2(ridge * 0.7, FEATHER));
	vec3 e = q - vec3(0.190, 0.030, 0.375);
	found = nearer(found, vec2(ball(e, 0.108), LID));
	found = nearer(found, vec2(ball(e - vec3(0.004, -0.010, 0.026), 0.094), EYE));
	vec2 beak = bow(o, vec3(0.0, 0.03, 0.46), vec3(0.0, -0.06, 0.62), vec3(0.0, -0.215, 0.535));
	found = nearer(found, vec2(beak.x - mix(0.056, 0.006, pow(beak.y, 1.6)), BEAK));
	return found;
}

float relief(vec3 p, float part) {
	vec3 o = to_owl(p);
	if (part == FEATHER) {
		return mix(get_plume(o, 80.0, 2.0) * 0.014, get_comb(o - vec3(0.0, 0.0, 0.6), 80.0, 2.0) * 0.014, smoothstep(-0.42, -0.30, o.y));
	}
	if (part == DISC) {
		vec3 r = turn_y(mirror(o) - vec3(0.205, 0.035, 0.34), 0.42);
		return get_comb(r + vec3(0.0, 0.0, 0.12), 60.0, 2.0) * 0.012;
	}
	return 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 o = to_owl(p);
	vec3 q = mirror(o);
	if (part == LID) {
		return matte(vec3(0.014, 0.010, 0.008), 0.5);
	}
	if (part == BEAK) {
		return matte(mix(vec3(0.42, 0.29, 0.13), vec3(0.075, 0.055, 0.04), smoothstep(-0.02, -0.17, o.y)), 0.3);
	}
	if (part == EYE) {
		vec2 at = q.xy - vec2(0.198, 0.020);
		float ring = length(at - vec2(-0.012, 0.0));
		vec3 amber = mix(vec3(0.80, 0.38, 0.03), vec3(0.26, 0.07, 0.008), smoothstep(0.040, 0.080, ring));
		Look look = matte(mix(vec3(0.004), amber, smoothstep(0.032, 0.037, ring)), 0.1);
		look.glow = look.color * 0.45 + vec3(0.9) * smoothstep(0.014, 0.008, length(at - vec2(-0.032, 0.030)));
		return look;
	}
	Look look;
	if (part == DISC) {
		vec3 r = turn_y(q - vec3(0.205, 0.035, 0.34), 0.42);
		float reach = length(r.xy * vec2(1.0, 0.92));
		float strand = get_comb(r + vec3(0.0, 0.0, 0.12), 50.0, 2.0);
		vec3 color = mix(vec3(0.36, 0.26, 0.17), vec3(0.78, 0.66, 0.48), strand);
		color = mix(color, vec3(0.055, 0.032, 0.020), smoothstep(0.195, 0.235, reach));
		look = matte(mix(vec3(0.10, 0.06, 0.035), color, smoothstep(0.08, 0.15, reach)), 0.7);
		look.fuzz = 0.7;
		return look;
	}
	float tuft = get_plume(o, 15.0, 0.0);
	float fine = get_plume(o, 60.0, 2.0);
	float bars = smoothstep(-0.25, 0.25, sin(o.y * 44.0 + tuft * 7.0));
	vec3 back = mix(vec3(0.075, 0.042, 0.025), vec3(0.34, 0.22, 0.135), bars * 0.6 + fine * 0.5);
	vec3 chest = mix(vec3(0.17, 0.095, 0.05), vec3(0.74, 0.60, 0.42), clamp(bars * 0.6 + fine * 0.5, 0.0, 1.0));
	vec3 color = mix(back, chest, smoothstep(0.55, 0.25, abs(atan(o.x, o.z))) * 0.9);
	float crown = smoothstep(-0.42, -0.30, o.y);
	float strand = get_comb(o - vec3(0.0, 0.0, 0.6), 60.0, 2.0) * 0.6 + get_comb(o - vec3(0.0, 0.0, 0.6), 24.0, 0.0) * 0.4;
	color = mix(color, mix(vec3(0.060, 0.034, 0.020), vec3(0.42, 0.275, 0.165), strand), crown);
	look = matte(color, 0.65);
	look.fuzz = 0.6;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
