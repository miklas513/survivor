const vec3 MOON = vec3(0.50, 0.58, -0.62);

vec3 to_scene(vec3 p) {
	return turn_y(turn_x(p - vec3(0.0, -0.42, 0.0), -0.30), 0.30);
}

float get_island(vec3 s) {
	float under = egg(s, vec3(0.88, 0.52, 0.66)) + 0.18 * (cloud(s * 3.0) - 0.5) * 2.0;
	return max(under, s.y - 0.06 * (cloud(s * 3.5 + 4.0) - 0.3)) * 0.7;
}

float get_moon(vec3 p) {
	return ball(p - MOON, 0.235);
}

Look get_moon_look(vec3 color, vec3 p) {
	Look look = matte(vec3(0.0), 1.0);
	look.glow = color * mix(0.55, 1.15, smoothstep(0.35, 0.60, cloud(p * 7.0)));
	return look;
}

Look get_ground(vec3 top, vec3 rock, vec3 s, vec3 n, float edge) {
	float grown = smoothstep(-0.10, 0.0, s.y + 0.05 * cloud(s * 9.0)) * smoothstep(0.1, 0.6, n.y);
	Look look = matte(mix(rock, top, grown) * mix(0.35, 1.4, cloud(s * 6.0)), 0.85);
	look.color += edge * rock * 0.6;
	return look;
}

float get_spine(vec3 p, vec3 a, vec3 b, vec3 c, float thick, float thin) {
	vec2 spine = bow(p, a, b, c);
	return spine.x - mix(thick, thin, spine.y);
}

float get_dead_tree(vec3 t) {
	float d = get_spine(t, vec3(0.0, -0.05, 0.0), vec3(-0.10, 0.45, 0.0), vec3(0.06, 0.88, 0.0), 0.105, 0.018);
	d = min(d, get_spine(t, vec3(-0.02, 0.36, 0.0), vec3(0.30, 0.46, 0.05), vec3(0.34, 0.86, 0.08), 0.055, 0.008));
	d = min(d, get_spine(t, vec3(-0.03, 0.48, 0.0), vec3(-0.36, 0.52, 0.05), vec3(-0.40, 0.94, 0.0), 0.050, 0.008));
	d = min(d, get_spine(t, vec3(0.20, 0.50, 0.03), vec3(0.42, 0.50, 0.05), vec3(0.54, 0.68, 0.0), 0.034, 0.006));
	d = min(d, get_spine(t, vec3(-0.24, 0.57, 0.02), vec3(-0.48, 0.52, 0.05), vec3(-0.60, 0.70, 0.02), 0.032, 0.006));
	d = min(d, get_spine(t, vec3(-0.03, 0.04, 0.0), vec3(-0.18, 0.05, 0.10), vec3(-0.30, -0.04, 0.12), 0.070, 0.010));
	d = min(d, get_spine(t, vec3(0.03, 0.04, 0.0), vec3(0.18, 0.05, 0.12), vec3(0.28, -0.04, 0.16), 0.070, 0.010));
	return (d + 0.016 * (cloud(t * vec3(14.0, 5.0, 14.0)) - 0.5)) * 0.75;
}
