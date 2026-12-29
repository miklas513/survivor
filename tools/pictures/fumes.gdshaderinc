float get_fumes(vec3 p) {
	vec3 q = mirror(p);
	float d = ball(q - vec3(0.56, -0.54, -0.02), 0.29);
	d = blend(d, ball(q - vec3(0.80, -0.26, -0.14), 0.16), 0.16);
	d = blend(d, ball(q - vec3(0.26, -0.70, 0.12), 0.24), 0.16);
	d = blend(d, egg(p - vec3(0.0, -0.76, 0.12), vec3(0.42, 0.18, 0.24)), 0.16);
	return (d - 0.17 * (cloud(p * 3.2) - 0.45)) * 0.6;
}

Look get_fume_look(vec3 color, vec3 p, vec3 n) {
	float wisp = cloud(p * vec3(3.0, 5.0, 3.0) + 2.0 * cloud(p * 2.4));
	Look look = matte(color * mix(0.15, 1.2, smoothstep(0.30, 0.65, wisp)), 0.95);
	look.fuzz = 0.5;
	look.glow = color * mix(0.10, 0.75, smoothstep(0.34, 0.62, wisp)) * pow(max(n.z, 0.0), 1.5);
	return look;
}
