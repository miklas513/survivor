Look get_green_orb(vec3 o, vec3 n, float strength) {
	float swirl = cloud(o * 4.0 + 3.0 * cloud(o * 2.0));
	Look look = get_gem(vec3(0.12, 0.62, 0.035), o, n, 0.4);
	look.color = vec3(0.05, 0.22, 0.02);
	look.glow += mix(vec3(0.02, 0.16, 0.012), vec3(0.55, 1.05, 0.10), smoothstep(0.35, 0.66, swirl)) * pow(max(n.z, 0.0), 1.4) * strength;
	return look;
}

float get_leaf(vec3 p, vec3 root, vec3 tip, float width) {
	vec2 spine = bow(p, root, mix(root, tip, 0.5) + vec3(0.0, 0.03, 0.05), tip);
	float shape = width * pow(sin(clamp(spine.y * 0.93 + 0.07, 0.0, 1.0) * 3.14159), 0.75);
	float vein = 0.010 * smoothstep(0.014, 0.004, spine.x);
	return max(spine.x - shape - 0.004, abs(p.z - mix(root.z, tip.z, spine.y)) - 0.026 - vein + 0.10 * spine.x) * 0.75;
}

Look get_leaf_look(vec3 color, vec3 p, float edge) {
	Look look = matte(color * mix(0.45, 1.3, cloud(p * 6.0)) + color * edge * 0.7, 0.45);
	look.skin = 0.35;
	return look;
}

Look get_bark(vec3 p, float edge) {
	Look look = matte(vec3(0.17, 0.105, 0.062) * mix(0.4, 1.4, cloud(p * 8.0)), 0.75);
	look.color += edge * vec3(0.12, 0.085, 0.055);
	return look;
}
