float get_heart(vec3 h) {
	vec3 q = vec3(sqrt(h.x * h.x + 0.0012), h.y, h.z * 1.55);
	float lobe = limb(q, vec3(0.285, 0.225, 0.0), vec3(0.015, -0.52, 0.0), 0.315, 0.045);
	return blend(lobe, egg(q - vec3(0.30, 0.25, 0.02), vec3(0.335, 0.335, 0.34)), 0.05) * 0.68;
}

float get_heart_rim(vec3 h) {
	return max(abs(get_heart(h) - 0.012) - 0.040, abs(h.z + 0.02) - 0.052) * 0.8;
}

float get_crazing(vec3 p) {
	return smoothstep(0.015, 0.003, abs(cloud(p * 4.2 + 9.0) - 0.5));
}

Look get_enamel(vec3 color, vec3 p, float edge) {
	float stain = smoothstep(0.30, 0.62, cloud(p * 3.4 + 5.0));
	Look look = matte(color * mix(0.42, 1.10, stain) * (1.0 - 0.75 * get_crazing(p)), 0.40);
	look.color = mix(look.color, color * 1.7, edge * 0.5);
	look.glow = color * 0.09;
	return look;
}
