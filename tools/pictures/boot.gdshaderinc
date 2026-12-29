float get_boot(vec3 b) {
	float shaft = limb(b * vec3(1.0, 1.0, 1.12), vec3(-0.06, -0.38, 0.0), vec3(-0.10, 0.52, 0.0), 0.165, 0.215);
	shaft = max(shaft, b.y - 0.56);
	float foot = limb(b * vec3(1.0, 1.0, 1.05), vec3(-0.08, -0.53, 0.0), vec3(0.42, -0.60, 0.0), 0.165, 0.115);
	foot = blend(foot, limb(b, vec3(0.02, -0.38, 0.0), vec3(0.30, -0.55, 0.0), 0.13, 0.11), 0.12);
	float d = blend(shaft, foot, 0.14);
	d += 0.014 * sin(b.y * 30.0 + b.x * 12.0) * smoothstep(0.22, 0.05, abs(b.y + 0.24));
	return max(d, -b.y - 0.665);
}

float get_sole(vec3 b) {
	vec2 at = vec2(clamp(b.x, -0.10, 0.44), 0.0);
	float width = mix(0.172, 0.132, smoothstep(-0.1, 0.45, b.x));
	float d = max(length(b.xz - at) - width, abs(b.y + 0.690) - 0.040);
	float heel = max(length(b.xz - vec2(-0.08, 0.0)) - 0.166, abs(b.y + 0.750) - 0.070);
	return min(d, max(heel, b.x - 0.05));
}

float get_boot_band(vec3 b, float height, float half_height, float thickness) {
	float d = limb(b * vec3(1.0, 1.0, 1.12), vec3(-0.06, -0.38, 0.0), vec3(-0.10, 0.52, 0.0), 0.165, 0.215);
	return max(abs(d) - thickness, abs(b.y - height) - half_height);
}
