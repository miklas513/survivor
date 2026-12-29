float get_segment(vec3 p, vec2 a, vec2 b, float wide_a, float wide_b) {
	vec2 pa = p.xy - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h) + abs(p.z) * 0.8 - mix(wide_a, wide_b, h);
}

float get_strike(vec3 p) {
	float d = get_segment(p, vec2(0.36, 0.92), vec2(-0.12, 0.26), 0.055, 0.150);
	d = min(d, get_segment(p, vec2(-0.12, 0.26), vec2(0.20, 0.12), 0.150, 0.125));
	d = min(d, get_segment(p, vec2(0.20, 0.12), vec2(-0.20, -0.36), 0.125, 0.095));
	d = min(d, get_segment(p, vec2(-0.20, -0.36), vec2(0.03, -0.42), 0.095, 0.075));
	return min(d, get_segment(p, vec2(0.03, -0.42), vec2(-0.32, -0.94), 0.075, 0.004));
}

Look get_lightning(vec3 hull, vec3 core, vec3 spark, float depth) {
	float heart = smoothstep(0.0, -0.075, depth);
	Look look = matte(vec3(0.0), 1.0);
	look.glow = mix(hull, core, heart) + spark * smoothstep(0.62, 1.0, heart);
	return look;
}
