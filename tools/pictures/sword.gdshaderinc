float get_blade(vec3 s, float reach, float width, float tip) {
	float up = clamp(s.y / reach, 0.0, 1.0);
	float half_width = width * mix(1.0, 0.70, up) * (1.0 - pow(up, tip));
	float blade = max(abs(s.x) * 0.34 + abs(s.z) - half_width * 0.34, max(-s.y, s.y - reach));
	float fuller = 0.022 * smoothstep(0.036, 0.022, abs(s.x)) * smoothstep(reach * 0.74, reach * 0.62, s.y);
	return max(blade, abs(s.z) - 0.045 + fuller) * 0.85;
}

float get_guard(vec3 s, float reach, float sag) {
	vec2 guard = bow(s, vec3(-reach, sag, 0.0), vec3(0.0, -sag, 0.0), vec3(reach, sag, 0.0));
	float bar = guard.x - 0.046 - 0.026 * smoothstep(0.32, 0.5, abs(guard.y - 0.5));
	return min(bar, block(s, vec3(0.095, 0.080, 0.080), 0.03));
}

float get_grip(vec3 s, float reach) {
	float twist = 0.008 * sin(s.y * 75.0 + atan(s.x, s.z));
	return (limb(s, vec3(0.0, -0.06, 0.0), vec3(0.0, -reach, 0.0), 0.050, 0.055) - twist) * 0.8;
}
