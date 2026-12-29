float get_axe_blade(vec3 s) {
	float d = length(s.xy - vec2(0.05, 0.0)) - 0.50;
	d = max(d, 0.36 - length(vec2(s.x - 0.13, abs(s.y) - 0.52)));
	d = max(d, -s.x);
	float thick = mix(0.085, 0.006, smoothstep(0.02, 0.54, length(s.xy - vec2(0.05, 0.0))));
	return max(d, abs(s.z) - thick) * 0.75;
}

float get_haft(vec3 s, float top, float bottom) {
	return (limb(s, vec3(0.0, bottom, 0.0), vec3(0.0, top, 0.0), 0.050, 0.044) - 0.010 * grain(s * vec3(22.0, 5.0, 22.0))) * 0.85;
}

float get_axe_socket(vec3 s) {
	float d = block(s, vec3(0.082, 0.150, 0.092), 0.03);
	return min(d, limb(s, vec3(0.0, 0.14, 0.0), vec3(0.0, 0.40, 0.0), 0.055, 0.004));
}

float get_axe_edge(vec3 s) {
	return smoothstep(0.41, 0.47, length(s.xy - vec2(0.05, 0.0)));
}

float get_wrapping(vec3 s, float top, float bottom) {
	float twist = 0.010 * sin(s.y * 70.0 + atan(s.x, s.z));
	return (limb(s, vec3(0.0, bottom, 0.0), vec3(0.0, top, 0.0), 0.062, 0.060) - twist) * 0.8;
}
