float get_dagger_steel(vec3 s) {
	float d = get_blade(s, 0.98, 0.155, 4.0);
	d = min(d, get_guard(s, 0.215, -0.05));
	return min(d, hoop(turn_x(s - vec3(0.0, -0.43, 0.0), 1.5708), 0.070, 0.026));
}
