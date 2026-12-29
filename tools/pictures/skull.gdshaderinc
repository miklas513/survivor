float get_skull(vec3 h) {
	vec3 q = mirror(h);
	float d = egg(h - vec3(0.0, 0.12, -0.06), vec3(0.32, 0.36, 0.40));
	d = blend(d, egg(h - vec3(0.0, -0.13, 0.10), vec3(0.20, 0.20, 0.27)), 0.10);
	d = blend(d, limb(q, vec3(0.13, -0.085, 0.315), vec3(0.27, -0.055, 0.08), 0.040, 0.036), 0.05);
	d = blend(d, limb(q, vec3(0.04, 0.085, 0.345), vec3(0.22, 0.100, 0.265), 0.034, 0.030), 0.05);
	float jaw = blend(limb(q, vec3(0.0, -0.425, 0.270), vec3(0.13, -0.385, 0.195), 0.055, 0.050), limb(q, vec3(0.13, -0.385, 0.195), vec3(0.205, -0.18, 0.02), 0.048, 0.040), 0.05);
	d = min(d, jaw);
	float teeth = max(egg(h - vec3(0.0, -0.295, 0.16), vec3(0.145, 0.085, 0.205)), 0.22 - h.z);
	teeth += 0.014 * pow(abs(cos(h.x * 66.0)), 6.0) * -1.0 + 0.010 + 0.016 * smoothstep(0.012, 0.0, abs(h.y + 0.300));
	d = min(d, teeth);
	d = carve(d, -egg(q - vec3(0.138, -0.002, 0.355), vec3(0.082, 0.070, 0.13)), 0.025);
	d = carve(d, -limb(q, vec3(0.010, -0.090, 0.42), vec3(0.030, -0.165, 0.42), 0.012, 0.024), 0.02);
	d = carve(d, -egg(q - vec3(0.21, -0.215, 0.24), vec3(0.055, 0.085, 0.10)), 0.05);
	return d;
}

float get_skull_relief(vec3 h) {
	float crack = smoothstep(0.035, 0.0, abs(cloud(h * 5.0 + 4.0) - 0.5)) * 0.007;
	return cloud(h * 10.0) * 0.014 - crack;
}
