vec3 get_spirit_fire(float heat) {
	vec3 fire = mix(vec3(0.004, 0.10, 0.075), vec3(0.015, 0.52, 0.33), smoothstep(0.0, 0.5, heat));
	return mix(fire, vec3(0.45, 1.5, 1.05), smoothstep(0.55, 1.0, heat));
}

float get_spirit_flames(vec3 f) {
	float d = egg(f - vec3(0.0, 0.05, -0.12), vec3(0.45, 0.46, 0.30));
	d = blend(d, get_tongue(f, vec3(0.0, 0.25, -0.10), vec3(-0.22, 0.70, 0.0), vec3(0.10, 1.10, 0.0), 0.30), 0.12);
	d = blend(d, get_tongue(f, vec3(-0.28, 0.10, -0.05), vec3(-0.58, 0.46, 0.0), vec3(-0.34, 0.86, 0.0), 0.18), 0.08);
	d = blend(d, get_tongue(f, vec3(0.28, 0.10, -0.05), vec3(0.58, 0.40, 0.0), vec3(0.42, 0.78, 0.0), 0.18), 0.08);
	return d * 0.7;
}

Look get_spirit(vec3 f, vec3 n) {
	float streak = cloud(f * vec3(10.0, 2.6, 8.0));
	Look look = matte(vec3(0.0), 1.0);
	look.glow = get_spirit_fire(clamp(pow(max(n.z, 0.0), 1.5) * mix(0.15, 1.15, streak), 0.0, 1.0));
	return look;
}

vec2 get_haunted_skull(vec3 h, float bone, float eye) {
	return nearer(vec2(get_skull(h), bone), vec2(ball(mirror(h) - vec3(0.138, -0.002, 0.275), 0.040), eye));
}

Look get_haunted_bone(vec3 h, float edge) {
	Look look = get_bone(h, edge);
	look.color *= vec3(0.88, 1.02, 0.94) * mix(1.0, 0.06, smoothstep(0.330, 0.285, h.z + abs(h.x) * 0.10) * step(-0.09, h.y) * step(h.y, 0.08) * step(abs(h.x), 0.21));
	look.glow = vec3(0.01, 0.20, 0.12) * smoothstep(0.125, 0.05, length(mirror(h) - vec3(0.138, -0.002, 0.29)));
	return look;
}
