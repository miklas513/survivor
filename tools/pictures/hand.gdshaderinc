struct Finger {
	vec3 base;
	vec3 lean;
	float reach;
	float thickness;
};

const Finger FINGERS[5] = Finger[5](
	Finger(vec3(-0.27, -0.03, 0.06), vec3(-0.62, 0.80, 0.05), 0.46, 0.092),
	Finger(vec3(-0.205, 0.25, 0.0), vec3(-0.09, 1.0, 0.0), 0.47, 0.086),
	Finger(vec3(-0.068, 0.27, 0.0), vec3(-0.03, 1.0, 0.0), 0.54, 0.088),
	Finger(vec3(0.070, 0.26, 0.0), vec3(0.06, 1.0, 0.0), 0.50, 0.086),
	Finger(vec3(0.200, 0.22, 0.0), vec3(0.13, 1.0, 0.0), 0.40, 0.078)
);

vec3 get_knuckle(Finger finger) {
	return finger.base + normalize(finger.lean) * finger.reach * 0.42;
}

vec3 get_upper_joint(Finger finger) {
	return get_knuckle(finger) + normalize(normalize(finger.lean) + vec3(0.0, 0.0, 0.55)) * finger.reach * 0.32;
}

vec3 get_tip_direction(Finger finger) {
	return normalize(normalize(finger.lean) + vec3(0.0, 0.0, 0.95));
}

float get_finger(vec3 g, Finger finger) {
	vec3 middle = get_knuckle(finger);
	vec3 upper = get_upper_joint(finger);
	vec3 tip = upper + get_tip_direction(finger) * finger.reach * 0.24;
	float d = limb(g, finger.base, middle, finger.thickness * 1.02, finger.thickness);
	d = blend(d, limb(g, middle, upper, finger.thickness, finger.thickness * 0.95), 0.02);
	return blend(d, limb(g, upper, tip, finger.thickness * 0.95, finger.thickness * 0.82), 0.02);
}

float get_hand(vec3 g) {
	float d = block(g - vec3(0.0, 0.02, 0.0), vec3(0.265, 0.27, 0.105), 0.10);
	d = blend(d, limb(g, vec3(-0.16, -0.18, 0.02), vec3(-0.30, 0.02, 0.06), 0.13, 0.095), 0.08);
	d = blend(d, egg(g - vec3(0.0, -0.36, 0.0), vec3(0.20, 0.20, 0.13)), 0.10);
	d = blend(d, get_finger(g, FINGERS[0]), 0.05);
	for (int i = 1; i < 5; i++) {
		d = min(d, get_finger(g, FINGERS[i]));
	}
	return d;
}

float get_flare(vec3 g) {
	float down = clamp((-g.y - 0.36) / 0.56, 0.0, 1.0);
	return length(g.xz * vec2(1.0, 1.35)) - mix(0.225, 0.43, pow(down, 1.15));
}

float get_cuff(vec3 g, float middle, float half_height, float thickness) {
	return max(abs(get_flare(g) - 0.012) - thickness, abs(g.y - middle) - half_height) * 0.75;
}
