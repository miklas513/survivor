float get_boulder(vec3 c) {
	float d = ball(c, 0.40) + 0.13 * (cloud(c * 2.6 + 5.0) - 0.5) * 2.0;
	d = carve(d, 0.13 - length(c - vec3(-0.13, 0.17, 0.36)), 0.03);
	d = carve(d, 0.10 - length(c - vec3(0.20, -0.10, 0.36)), 0.03);
	return carve(d, 0.07 - length(c - vec3(-0.18, -0.18, 0.33)), 0.03) * 0.75;
}

float get_meteor_tail(vec3 f) {
	float d = egg(f - vec3(0.0, 0.05, -0.12), vec3(0.45, 0.46, 0.32));
	d = blend(d, get_tongue(f, vec3(0.0, 0.10, -0.08), vec3(0.03, 0.70, 0.0), vec3(0.0, 1.40, 0.0), 0.32), 0.10);
	d = blend(d, get_tongue(f, vec3(-0.32, 0.10, 0.0), vec3(-0.38, 0.45, 0.0), vec3(-0.26, 0.98, 0.0), 0.13), 0.05);
	return blend(d, get_tongue(f, vec3(0.32, 0.10, 0.0), vec3(0.38, 0.45, 0.0), vec3(0.28, 0.86, 0.0), 0.13), 0.05) * 0.75;
}
