float get_feather(vec3 w, vec3 root, vec3 tip, float width) {
	vec2 spine = bow(w, root, mix(root, tip, 0.5) + vec3(0.0, 0.10, 0.03), tip);
	float shape = width * pow(clamp(spine.y * 5.0, 0.0, 1.0), 0.5) * pow(1.0 - spine.y, 0.42);
	return max(spine.x - shape - 0.004, abs(w.z - mix(root.z, tip.z, spine.y)) - 0.030) * 0.8;
}

float get_barbs(vec3 w) {
	return sin((w.x * 0.6 - w.y) * 95.0 + 6.0 * cloud(w * 4.0));
}
