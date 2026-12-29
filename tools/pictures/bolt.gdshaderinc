float get_bolt_shard(vec3 s) {
	return get_shard(s, 0.98, 0.42, 0.170);
}

float get_bolt_claw(vec3 s) {
	vec3 q = mirror(s);
	vec2 claw = bow(q, vec3(0.02, -0.52, 0.0), vec3(0.34, -0.36, 0.06), vec3(0.17, 0.12, 0.08));
	float d = claw.x - mix(0.060, 0.008, claw.y);
	claw = bow(s, vec3(0.0, -0.52, 0.0), vec3(0.0, -0.30, 0.34), vec3(0.0, 0.08, 0.17));
	d = min(d, claw.x - mix(0.055, 0.008, claw.y));
	return min(d, egg(s - vec3(0.0, -0.52, 0.0), vec3(0.085, 0.10, 0.085)));
}
