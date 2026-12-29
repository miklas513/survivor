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
	float pores = grain(h * 95.0) * 0.0022;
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
