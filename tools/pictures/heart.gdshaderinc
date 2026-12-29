float get_heart(vec3 h) {
	vec3 q = vec3(sqrt(h.x * h.x + 0.0012), h.y, h.z * 1.12);
	float lobe = limb(q, vec3(0.285, 0.225, 0.0), vec3(0.015, -0.52, 0.0), 0.315, 0.045);
	return blend(lobe, egg(q - vec3(0.30, 0.25, 0.02), vec3(0.335, 0.335, 0.34)), 0.05) * 0.9;
}

Look get_flesh(vec3 p, vec3 n) {
	Look look = get_gem(vec3(0.80, 0.010, 0.018), p, n, 0.35);
	float vein = smoothstep(0.040, 0.0, abs(cloud(p * 3.6 + 9.0) - 0.5));
	look.color = vec3(0.34, 0.006, 0.010) * mix(0.6, 1.3, cloud(p * 5.0)) * (1.0 - 0.55 * vein);
	look.rough = 0.26;
	look.gem = 0.35;
	look.skin = 0.5;
	look.glow = look.glow * 0.5 + vec3(0.075, 0.001, 0.002);
	return look;
}
