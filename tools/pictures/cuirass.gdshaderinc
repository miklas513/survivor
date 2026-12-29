float get_torso(vec3 c) {
	float chest = egg(c - vec3(0.0, 0.14, 0.0), vec3(0.50, 0.50, 0.34));
	float waist = egg(c - vec3(0.0, -0.32, 0.0), vec3(0.375, 0.42, 0.265));
	float d = blend(chest, waist, 0.18);
	vec3 q = mirror(c);
	d = blend(d, egg(q - vec3(0.185, 0.13, 0.20), vec3(0.205, 0.19, 0.145)), 0.10);
	d = blend(d, limb(q, vec3(0.24, 0.40, 0.0), vec3(0.40, 0.42, 0.0), 0.15, 0.13), 0.12);
	return d;
}

float get_openings(vec3 c) {
	vec3 q = mirror(c);
	float neck = limb(c, vec3(0.0, 0.50, 0.10), vec3(0.0, 0.90, 0.14), 0.175, 0.30);
	float arm = limb(q, vec3(0.535, 0.20, 0.0), vec3(0.85, 0.24, 0.0), 0.185, 0.24);
	return min(neck, arm);
}

float get_shell(vec3 c) {
	float torso = get_torso(c);
	float d = max(torso, -torso - 0.05);
	return max(max(d, -get_openings(c)), -c.y - 0.40);
}

float get_opening_trim(vec3 c) {
	return max(abs(get_torso(c) - 0.005) - 0.030, abs(get_openings(c) - 0.020) - 0.030);
}

float get_skirt(vec3 c, float lames) {
	float down = -c.y - 0.36;
	float lame = fract(down * lames);
	float around = length(c.xz * vec2(1.0, 1.32)) - 0.355 - max(down, 0.0) * 0.42 + 0.020 * lame;
	return max(abs(around) - 0.022, max(-down, down - 0.36)) * 0.75;
}

float get_pauldron(vec3 c) {
	vec3 q = turn_z(mirror(c) - vec3(0.475, 0.375, 0.0), 0.45);
	float d = egg(q, vec3(0.245, 0.165, 0.250));
	float lame = fract(q.x * 7.5 + 0.2);
	return max(max(d + lame * 0.026, -d - 0.05), -q.y - 0.035) * 0.75;
}
