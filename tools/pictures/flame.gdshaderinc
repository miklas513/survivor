float get_tongue(vec3 p, vec3 root, vec3 bend, vec3 tip, float width) {
	vec2 tongue = bow(p, root, bend, tip);
	return tongue.x - width * pow(1.0 - tongue.y, 0.65) - 0.003;
}

vec3 get_fire(float heat) {
	vec3 fire = mix(vec3(0.50, 0.018, 0.001), vec3(1.35, 0.20, 0.008), smoothstep(0.0, 0.45, heat));
	fire = mix(fire, vec3(2.1, 0.85, 0.09), smoothstep(0.40, 0.75, heat));
	return mix(fire, vec3(2.6, 1.9, 0.75), smoothstep(0.75, 1.0, heat));
}
