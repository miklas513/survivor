float get_crack(vec3 p) {
	return smoothstep(0.045, 0.006, abs(cloud(p * 3.4 + 7.0) - 0.5));
}

float get_flame_relief(vec3 f) {
	return cloud(f * vec3(11.0, 3.4, 9.0)) * 0.06;
}

float get_ember_relief(vec3 p) {
	return cloud(p * 11.0) * 0.022 + get_crack(p) * 0.03;
}

Look get_flame(vec3 f, vec3 n, float cooling) {
	float streak = cloud(f * vec3(10.0, 2.6, 8.0));
	float heat = pow(max(n.z, 0.0), 1.5) * mix(1.0, 0.36, cooling);
	Look look = matte(vec3(0.0), 1.0);
	look.glow = get_fire(clamp(heat * mix(0.22, 1.18, streak), 0.0, 1.0));
	return look;
}

Look get_ember(vec3 p, vec3 n, float edge) {
	Look look = matte(vec3(0.040, 0.027, 0.024) * mix(0.5, 1.4, cloud(p * 9.0)), 0.7);
	look.glow = get_fire(0.80) * get_crack(p) * 0.9 + vec3(0.30, 0.055, 0.004) * edge;
	look.glow += vec3(0.40, 0.06, 0.003) * pow(1.0 - max(n.z, 0.0), 2.0);
	return look;
}
