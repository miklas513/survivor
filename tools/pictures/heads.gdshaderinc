const float SKIN = 21.0;
const float EYE = 22.0;
const float LIPS = 23.0;

float get_nose(vec3 h, vec3 q, float hook) {
	float bridge = limb(h, vec3(0.0, 0.055, 0.325), vec3(0.0, -0.06, 0.40 + hook), 0.030, 0.030);
	bridge = blend(bridge, limb(h, vec3(0.0, -0.06, 0.40 + hook), vec3(0.0, -0.165 - hook * 0.4, 0.435), 0.030, 0.042), 0.03);
	return blend(bridge, egg(q - vec3(0.045, -0.165, 0.375), vec3(0.030, 0.026, 0.042)), 0.03);
}

vec2 get_head(vec3 h, float gaunt, float hook, float squint) {
	vec3 q = vec3(abs(h.x), h.yz);
	float d = egg(h - vec3(0.0, 0.12, -0.07), vec3(0.325, 0.37, 0.41));
	d = blend(d, egg(h - vec3(0.0, -0.15, 0.05), vec3(0.245 - gaunt * 0.03, 0.31, 0.29)), 0.12);
	d = blend(d, egg(h - vec3(0.0, -0.40, 0.225), vec3(0.095, 0.075, 0.085)), 0.11);
	d = blend(d, ball(q - vec3(0.195, -0.26, 0.02), 0.055), 0.12);
	d = blend(d, egg(q - vec3(0.185, -0.075, 0.225), vec3(0.075, 0.05, 0.07)), 0.07);
	d = carve(d, -ball(q - vec3(0.235, -0.235, 0.27), 0.05 + gaunt * 0.05), 0.12);
	d = carve(d, -egg(q - vec3(0.140, 0.000, 0.385), vec3(0.085, 0.060, 0.09)), 0.07);
	d = blend(d, limb(q, vec3(0.045, 0.075, 0.345), vec3(0.215, 0.085, 0.265), 0.028, 0.022), 0.05);
	d = blend(d, get_nose(h, q, hook), 0.035);
	vec3 eye = q - vec3(0.140, -0.005, 0.250);
	float lid = ball(eye, 0.083);
	float opening = abs(eye.y + 0.006 - 0.012 * (1.0 - pow(eye.x / 0.07, 2.0))) - 0.024 * (1.0 - squint) * (1.0 - pow(clamp(abs(eye.x) / 0.066, 0.0, 1.0), 2.0));
	lid = carve(lid, -max(opening, -eye.z), 0.008);
	d = blend(d, lid, 0.018);
	float upper = limb(q, vec3(0.0, -0.268, 0.365), vec3(0.085, -0.288, 0.300), 0.020, 0.008);
	float lower = limb(q, vec3(0.0, -0.308, 0.355), vec3(0.075, -0.298, 0.305), 0.024, 0.008);
	float lips = min(upper, lower);
	vec2 found = vec2(blend(d, lips, 0.018), SKIN);
	if (lips < d + 0.004) {
		found.y = LIPS;
	}
	vec3 ear = turn_y(q - vec3(0.325, -0.03, -0.04), 0.35);
	float shell = carve(egg(ear, vec3(0.03, 0.095, 0.06)), -egg(ear - vec3(0.03, 0.01, 0.015), vec3(0.025, 0.065, 0.035)), 0.02);
	found.x = blend(found.x, shell, 0.02);
	return nearer(found, vec2(ball(eye, 0.074), EYE));
}

float get_skin_relief(vec3 h, float age) {
	float pores = grain(h * 95.0) * 0.0009;
	float wrinkles = cloud(vec3(h.x * 5.0, h.y * 26.0, h.z * 7.0)) * 0.020 * smoothstep(-0.05, 0.2, h.y);
	wrinkles += cloud(vec3(abs(h.x) * 20.0 + h.y * 12.0, h.y * 7.0, h.z * 6.0)) * 0.016;
	return pores + wrinkles * age;
}

Look get_skin(vec3 h, vec3 tone) {
	float flush = smoothstep(0.16, 0.0, length(h - vec3(0.0, -0.15, 0.43))) + smoothstep(0.13, 0.0, length(vec3(abs(h.x), h.yz) - vec3(0.17, -0.12, 0.27))) * 0.7;
	vec3 color = tone * mix(0.72, 1.16, cloud(h * 9.0));
	color = mix(color, color * vec3(1.18, 0.66, 0.55), clamp(flush, 0.0, 1.0) * 0.7);
	float socket = smoothstep(0.13, 0.05, length(vec3(abs(h.x), h.yz) - vec3(0.14, 0.0, 0.32)));
	color = mix(color, color * vec3(0.55, 0.40, 0.40), socket * 0.7);
	Look look = matte(color, 0.48);
	look.skin = 1.0;
	return look;
}

Look get_eye(vec3 h, vec3 iris, vec2 gaze) {
	vec2 at = vec2(h.x - sign(h.x) * 0.140, h.y + 0.005) - gaze;
	float ring = length(at);
	vec3 color = vec3(0.50, 0.44, 0.38) * smoothstep(0.075, 0.03, ring);
	color = mix(color, iris, smoothstep(0.034, 0.029, ring));
	color = mix(color, vec3(0.004), smoothstep(0.016, 0.012, ring));
	Look look = matte(color, 0.12);
	look.glow = vec3(0.9, 0.8, 0.65) * smoothstep(0.009, 0.004, length(at - vec2(-0.012, 0.013)));
	return look;
}

float get_hood(vec3 h, float peak) {
	float outer = egg(h - vec3(0.0, 0.05, -0.06), vec3(0.45, 0.49, 0.50));
	outer = blend(outer, limb(h, vec3(0.0, 0.34, 0.12), vec3(0.0, 0.50 + peak, -0.20), 0.15, 0.03), 0.20);
	outer = blend(outer, limb(h, vec3(0.0, -0.38, -0.10), vec3(0.0, -0.80, -0.10), 0.42, 0.62), 0.16);
	float around = atan(h.x, h.z + 0.1);
	outer += 0.016 * sin(around * 9.0 + h.y * 9.0) * smoothstep(-0.05, -0.45, h.y);
	float opening = egg(h - vec3(0.0, -0.05, 0.60), vec3(0.265, 0.41, 0.56));
	float hollow = egg(h - vec3(0.0, 0.02, 0.02), vec3(0.395, 0.44, 0.47));
	return carve(carve(outer, -opening, 0.06), -hollow, 0.03) * 0.75;
}

float get_shoulders(vec3 p, vec3 radii) {
	float body = egg(p, radii);
	float around = atan(p.x, p.z + 0.1);
	return (body + 0.026 * sin(around * 14.0 + p.y * 4.0) * smoothstep(0.42, 0.1, p.y)) * 0.7;
}

float get_long_hair(vec3 h) {
	vec3 q = mirror(h);
	float d = egg(h - vec3(0.0, 0.10, -0.08), vec3(0.385, 0.435, 0.45));
	d = blend(d, limb(q, vec3(0.31, 0.02, 0.05), vec3(0.33, -0.45, 0.10), 0.09, 0.13), 0.08);
	d = blend(d, limb(q, vec3(0.33, -0.45, 0.10), vec3(0.30, -1.10, 0.26), 0.13, 0.10), 0.05);
	d = carve(d, -egg(h - vec3(0.0, -0.11, 0.50), vec3(0.235, 0.385, 0.38)), 0.05);
	return (d + get_strands(h, 26.0, 1.0) * 0.045 - 0.02) * 0.6;
}

vec2 get_soft_head(vec3 h, float squint) {
	vec3 q = mirror(h);
	float d = egg(h - vec3(0.0, 0.12, -0.07), vec3(0.315, 0.365, 0.40));
	d = blend(d, egg(h - vec3(0.0, -0.12, 0.06), vec3(0.228, 0.27, 0.275)), 0.12);
	d = blend(d, egg(h - vec3(0.0, -0.345, 0.225), vec3(0.062, 0.058, 0.070)), 0.13);
	d = blend(d, ball(q - vec3(0.155, -0.215, 0.05), 0.050), 0.12);
	d = blend(d, egg(q - vec3(0.168, -0.080, 0.232), vec3(0.075, 0.060, 0.065)), 0.10);
	d = carve(d, -egg(q - vec3(0.140, 0.004, 0.395), vec3(0.082, 0.056, 0.085)), 0.08);
	d = blend(d, limb(q, vec3(0.050, 0.085, 0.335), vec3(0.205, 0.095, 0.262), 0.016, 0.014), 0.06);
	float nose = limb(h, vec3(0.0, 0.050, 0.320), vec3(0.0, -0.125, 0.408), 0.020, 0.026);
	nose = blend(nose, egg(q - vec3(0.030, -0.138, 0.368), vec3(0.022, 0.018, 0.030)), 0.025);
	d = blend(d, nose, 0.040);
	vec3 eye = q - vec3(0.140, -0.003, 0.250);
	float lid = ball(eye, 0.083);
	float along = clamp(abs(eye.x) / 0.070, 0.0, 1.0);
	float opening = abs(eye.y + 0.004 - eye.x * 0.16 - 0.010 * (1.0 - along * along)) - 0.026 * (1.0 - squint) * (1.0 - along * along);
	lid = carve(lid, -max(opening, -eye.z), 0.006);
	d = blend(d, lid, 0.020);
	float upper = limb(q, vec3(0.0, -0.222, 0.352), vec3(0.070, -0.236, 0.302), 0.016, 0.006);
	float lower = limb(q, vec3(0.0, -0.258, 0.342), vec3(0.060, -0.246, 0.300), 0.024, 0.008);
	float lips = min(upper, lower);
	vec2 found = vec2(blend(d, lips, 0.014), lips < d + 0.003 ? LIPS : SKIN);
	return nearer(found, vec2(ball(eye, 0.074), EYE));
}

Look get_soft_skin(vec3 h, vec3 tone) {
	Look look = get_skin(h, tone);
	vec2 at = mirror(h).xy - vec2(0.143, 0.006);
	float lashes = smoothstep(0.055, 0.030, length(at * vec2(0.62, 1.35)));
	look.color = mix(look.color, look.color * vec3(0.16, 0.13, 0.14), lashes * 0.85);
	look.rough = 0.55;
	return look;
}
